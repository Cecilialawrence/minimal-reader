import 'dart:async';
import 'dart:collection';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/services.dart' show SystemChrome, SystemUiMode;
import 'package:material_ui/material_ui.dart';

import '../../core/data/book_service.dart';
import '../../core/data/database.dart';
import '../../core/import/book_importer.dart';
import '../../core/reader/paginator.dart';
import '../../core/reader/reader_settings.dart';
import '../../core/reader/reading_position.dart';
import '../../core/reader/text_formatter.dart';
import '../../platform/book_text_loader.dart';
import 'catalog_sheet.dart';
import 'cjk_justified_text.dart';
import 'cn_book_typesetter.dart';
import 'reader_palette.dart';
import 'settings_sheet.dart';
import 'text_painter_pager.dart';

/// 正文加载器（全文）。可注入：widget 测试里换成内存文本。
typedef BookTextLoader = Future<String> Function(Book book);

/// 阅读页。
///
/// 交互对齐三区点击：
/// - 左 30%：上一页（滚动模式向上翻一屏）
/// - 中 40%：呼出/收起菜单（顶部书名与返回、底部工具栏）
/// - 右 30%：下一页（滚动模式向下翻一屏）
///
/// 稳定性与性能约束：
/// - `indexVersion >= 2` 的书按章 seek 懒加载 + 10 章 LRU 缓存，不把 50MB 全书塞进内存。
/// - `LayoutBuilder` 位于 `SafeArea` 内部，保证分页测量高度与真实可见区域严格一致。
/// - `_layoutKey` 包含宽/高/章/字号/行距/字体/textScaler/编码。
/// - 进度恢复启用双锚点（章节标题 + 章内 20 字指纹）。
/// - 滚动模式使用 500ms 防抖 + `ScrollEnd` 落盘；`dispose` 先快照偏移再销毁 controller。
class ReaderPage extends StatefulWidget {
  const ReaderPage({
    super.key,
    required this.db,
    required this.book,
    this.textLoader,
    this.chromeVisibleAtStart = false,
  });

  final AppDatabase db;
  final Book book;
  final BookTextLoader? textLoader;

  /// 测试用：初始是否显示菜单。
  final bool chromeVisibleAtStart;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> with WidgetsBindingObserver {
  static const double _turnZoneRatio = 0.3;
  static const int _maxCachedChapters = 16;
  static const double _pagedSwipeThreshold = 48.0;
  static const double _scrollExtendThreshold = 1000.0;

  EdgeInsets get _padding => EdgeInsets.symmetric(
        horizontal: _settings.horizontalMargin,
        vertical: 16,
      );

  late Book _book = widget.book;
  int get _bookId => _book.id;

  bool _loading = true;
  bool _loadingChapter = false;
  String? _error;

  /// 全量模式文本（仅用于测试注入 `textLoader` 或旧版 `indexVersion < 2`）。
  String? _fullText;

  /// 按章懒加载缓存（`chapterIdx → cleanedChapterText`）。
  final LinkedHashMap<int, String> _chapterCache = LinkedHashMap<int, String>();

  List<Chapter> _chapters = const [];
  List<PageSlot> _pages = const [];
  int _chapterIndex = 0;
  int _pageIndex = 0;
  int? _pendingOffset;
  int _lastKnownOffset = 0;
  String? _layoutKey;
  ReaderSettings _settings = const ReaderSettings();
  PageController? _controller;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _scrollViewportKey = GlobalKey();
  static const ValueKey<String> _scrollCenterKey =
      ValueKey<String>('scroll_center');
  int _scrollBaseChapter = 0;
  final List<int> _scrollBefore = <int>[];
  final List<int> _scrollAfter = <int>[];
  final Map<int, GlobalKey> _scrollChapterKeys = <int, GlobalKey>{};
  final Set<int> _scrollLoadingChapters = <int>{};
  bool _scrollRestored = false;
  Timer? _scrollSaveTimer;
  int _loadEpoch = 0;
  double _edgeOverscroll = 0;
  bool _edgeSwitchTriggered = false;

  late bool _chromeVisible = widget.chromeVisibleAtStart;

  bool get _useLazyChapters =>
      widget.textLoader == null && _book.indexVersion >= 2;

  ReaderPalette get _palette => ReaderPalette.of(_settings.theme);

  TextStyle _styleFor(ReaderPalette palette) => applyReaderFont(
        TextStyle(
          fontSize: _settings.fontSize,
          height: _settings.lineHeight,
          letterSpacing: _settings.letterSpacing,
          color: palette.foreground,
        ),
        _settings.font,
      );

  /// 经中文段首缩进排版后的显示文本（不修改原始字节偏移）。
  /// 中文书版（静读天下）采用像素级 2em 缩进，不在文本里插入 `\u3000\u3000`；
  /// 日轻清朗版保留全角空格段首缩进与原有呼吸节奏。
  String _displayChapterText(int index) {
    final raw = _chapterTextAt(index);
    if (index < 0 || index >= _chapters.length) return raw;
    final useCharIndent =
        _settings.layoutStyle == ReaderLayoutStyle.lightNovel &&
            _settings.firstLineIndent;
    return TextFormatter.formatChapter(
      raw,
      indent: useCharIndent,
      chapterTitle: _chapters[index].title,
    );
  }

  void _resetScrollWindow(int baseChapter) {
    _scrollBaseChapter = baseChapter;
    _scrollBefore.clear();
    _scrollAfter
      ..clear()
      ..add(baseChapter);
    _scrollChapterKeys.clear();
    _scrollLoadingChapters.clear();
    _scrollRestored = false;
  }

  GlobalKey _keyForScrollChapter(int chapterIdx) =>
      _scrollChapterKeys.putIfAbsent(chapterIdx, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setEnabledSystemUIMode(
      _chromeVisible ? SystemUiMode.edgeToEdge : SystemUiMode.immersiveSticky,
    );
    unawaited(_load());
  }

  @override
  void dispose() {
    // 关键：必须在 dispose _scrollController 之前抓取当前偏移快照，
    // 否则 hasClients 变为 false 会把滚动模式进度覆盖归零。
    final canSave = !_loading && _error == null && _chapters.isNotEmpty;
    final snapChapter = _chapterIndex;
    final snapOffset = canSave ? _currentCharOffset() : 0;
    final snapText = canSave ? (_cachedChapterText(snapChapter) ?? '') : '';

    _scrollSaveTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _controller?.dispose();
    _scrollController.dispose();

    if (canSave) {
      unawaited(_saveProgress(
        chapterIdx: snapChapter,
        charOffset: snapOffset,
        chapterTextOverride: snapText,
      ));
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _scrollSaveTimer?.cancel();
      unawaited(_saveProgress());
    }
  }

  String? _cachedChapterText(int index) {
    if (index < 0 || index >= _chapters.length) return '';
    if (!_useLazyChapters) {
      final text = _fullText;
      if (text == null || text.isEmpty) return '';
      final chapter = _chapters[index];
      final start = chapter.charStart.clamp(0, text.length);
      final end = chapter.charEnd.clamp(start, text.length);
      return text.substring(start, end);
    }
    return _chapterCache[index];
  }

  String _chapterTextAt(int index) => _cachedChapterText(index) ?? '';

  void _putChapterCache(int index, String text) {
    _chapterCache.remove(index);
    _chapterCache[index] = text;
    if (_chapterCache.length > _maxCachedChapters) {
      _chapterCache.remove(_chapterCache.keys.first);
    }
  }

  Future<String> _ensureChapterLoaded(int index, int epoch) async {
    final hit = _cachedChapterText(index);
    if (hit != null) return hit;
    final chapter = _chapters[index];
    final loaded = await loadChapterText(_book, chapter);
    if (epoch == _loadEpoch && mounted) {
      _putChapterCache(index, loaded);
    }
    return loaded;
  }

  void _prefetchAdjacent(int index, int epoch) {
    if (!_useLazyChapters) return;
    final next = index + 1;
    if (next < _chapters.length && !_chapterCache.containsKey(next)) {
      unawaited(_ensureChapterLoaded(next, epoch).catchError((_) => ''));
    }
    final prev = index - 1;
    if (prev >= 0 && !_chapterCache.containsKey(prev)) {
      unawaited(_ensureChapterLoaded(prev, epoch).catchError((_) => ''));
    }
  }

  Future<void> _load() async {
    final epoch = ++_loadEpoch;
    try {
      final latestBook = await (widget.db.select(widget.db.books)
            ..where((t) => t.id.equals(_bookId))
            ..limit(1))
          .get();
      if (latestBook.isNotEmpty) {
        _book = latestBook.first;
      }

      final chapters = await (widget.db.select(widget.db.chapters)
            ..where((t) => t.bookId.equals(_bookId))
            ..orderBy([(t) => drift.OrderingTerm.asc(t.idx)]))
          .get();
      final saved = await (widget.db.select(widget.db.readingProgressEntries)
            ..where((t) => t.bookId.equals(_bookId)))
          .getSingleOrNull();
      final settingRows = await widget.db.select(widget.db.settings).get();
      final settings = ReaderSettings.fromMap(
        {for (final row in settingRows) row.key: row.value},
      );

      if (!mounted || epoch != _loadEpoch) return;
      if (chapters.isEmpty) {
        setState(() {
          _chapters = const [];
          _loading = false;
          _error = '这本书没有解析出任何章节';
        });
        return;
      }

      // 双锚点第一步：优先匹配章节标题，防止分章变化后跳错章。
      final index = ReadingPosition.resolveChapterIndex(
        [for (final c in chapters) c.title],
        saved?.chapterIdx ?? 0,
        saved?.anchorChapterTitle,
      );

      _chapters = chapters;
      _chapterCache.clear();
      _fullText = null;

      String chapterText;
      if (_useLazyChapters) {
        chapterText = await loadChapterText(_book, chapters[index]);
        _putChapterCache(index, chapterText);
      } else {
        final full = await (widget.textLoader ?? loadBookText)(_book);
        _fullText = full;
        final c = chapters[index];
        final start = c.charStart.clamp(0, full.length);
        final end = c.charEnd.clamp(start, full.length);
        chapterText = full.substring(start, end);
      }

      if (!mounted || epoch != _loadEpoch) return;

      // 若章节标题漂移导致切换了章节，仍用锚点指纹尝试定位；未命中则回落保存偏移。
      final offset = ReadingPosition.resolveOffset(
        chapterText,
        saved?.charOffset ?? 0,
        saved?.anchorText,
      );

      setState(() {
        _chapterIndex = index;
        _pendingOffset = offset;
        _lastKnownOffset = offset;
        _settings = settings;
        _pages = const [];
        _layoutKey = null;
        _resetScrollWindow(index);
        _loading = false;
        _loadingChapter = false;
        _error = null;
        _controller?.dispose();
        _controller = null;
      });
      _prefetchAdjacent(index, epoch);
    } catch (e) {
      if (!mounted || epoch != _loadEpoch) return;
      setState(() {
        _error = '打开失败：$e';
        _loading = false;
        _loadingChapter = false;
      });
    }
  }

  // ---------- 分页 ----------

  void _schedulePaginate(double width, double height, TextScaler scaler) {
    if (_chapters.isEmpty ||
        _loadingChapter ||
        _settings.mode != ReaderMode.paged) {
      return;
    }
    final contentWidth = width - _padding.horizontal;
    final contentHeight = height - _padding.vertical;
    if (contentWidth <= 1 || contentHeight <= 1) return;

    final chapterText = _cachedChapterText(_chapterIndex);
    if (chapterText == null) return;

    final style = _styleFor(_palette);
    final key = '${_book.id}|${_book.encoding}|'
        '${contentWidth.toStringAsFixed(1)}|${contentHeight.toStringAsFixed(1)}|'
        '$_chapterIndex|${_settings.fontSize}|${_settings.lineHeight}|'
        '${_settings.letterSpacing}|${_settings.paragraphSpacing}|'
        '${_settings.horizontalMargin}|${_settings.font.name}|'
        '${_settings.layoutStyle.name}|${_settings.firstLineIndent}|'
        '${style.fontFamily ?? ''}|${scaler.scale(1.0).toStringAsFixed(3)}';
    if (key == _layoutKey) return;
    _layoutKey = key;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || key != _layoutKey) return;
      _paginate(contentWidth, contentHeight, scaler, key);
    });
  }

  void _paginate(
    double width,
    double height,
    TextScaler scaler,
    String cacheKey,
  ) {
    if (_cachedChapterText(_chapterIndex) == null) return;
    final chapterText = _displayChapterText(_chapterIndex);

    final preserve = _pendingOffset ??
        (_pages.isEmpty || _pageIndex >= _pages.length
            ? _lastKnownOffset
            : _pages[_pageIndex].start);
    _pendingOffset = null;

    final pages = TextPainterPager.paginate(
      text: chapterText,
      style: _styleFor(_palette),
      maxWidth: width,
      maxHeight: height,
      textScaler: scaler,
      paragraphSpacing: _settings.paragraphSpacing,
      layoutStyle: _settings.layoutStyle,
      firstLineIndent: _settings.firstLineIndent,
      chapterTitle: _chapters[_chapterIndex].title,
      textAlign: TextAlign.justify,
      cacheKey: cacheKey,
    );

    final target = ReadingPosition.pageOfOffset(pages, preserve);
    _lastKnownOffset = pages[target].start;
    setState(() {
      _pages = pages;
      _pageIndex = target;
    });

    if (_controller == null) {
      _controller = PageController(initialPage: target);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final controller = _controller;
        if (controller != null &&
            controller.hasClients &&
            controller.page?.round() != target) {
          controller.jumpToPage(target);
        }
      });
    }

    unawaited(_saveProgress());
  }

  // ---------- 连续无缝滚动模式（参照静读天下） ----------

  double? _viewportTopGlobal() {
    final obj = _scrollViewportKey.currentContext?.findRenderObject();
    if (obj is! RenderBox || !obj.hasSize) return null;
    return obj.localToGlobal(Offset.zero).dy;
  }

  void _restoreScrollIfNeeded() {
    if (_settings.mode != ReaderMode.scroll ||
        _scrollRestored ||
        _loadingChapter) {
      return;
    }
    if (!_scrollController.hasClients) return;
    final chapterText = _displayChapterText(_scrollBaseChapter);
    final target = (_pendingOffset ?? 0).clamp(0, chapterText.length);
    _pendingOffset = null;
    _scrollRestored = true;

    final baseObj =
        _scrollChapterKeys[_scrollBaseChapter]?.currentContext?.findRenderObject();
    final baseHeight = (baseObj is RenderBox && baseObj.hasSize)
        ? baseObj.size.height
        : _scrollController.position.maxScrollExtent;

    if (chapterText.isNotEmpty && baseHeight > 0) {
      final ratio = target / chapterText.length;
      final pos = _scrollController.position;
      final jumpTarget =
          (ratio * baseHeight).clamp(pos.minScrollExtent, pos.maxScrollExtent);
      _scrollController.jumpTo(jumpTarget);
    }
    _lastKnownOffset = target;
    unawaited(_saveProgress());
    _maybeExtendScrollWindow();
  }

  void _maybeExtendScrollWindow() {
    if (_settings.mode != ReaderMode.scroll ||
        !_scrollRestored ||
        !_scrollController.hasClients ||
        _chapters.isEmpty) {
      return;
    }
    final pos = _scrollController.position;
    final epoch = _loadEpoch;

    // 接近底部：静默预加载并无缝拼接下一章
    if (_scrollAfter.isNotEmpty &&
        pos.maxScrollExtent - pos.pixels < _scrollExtendThreshold) {
      final nextIdx = _scrollAfter.last + 1;
      if (nextIdx < _chapters.length &&
          !_scrollLoadingChapters.contains(nextIdx)) {
        _scrollLoadingChapters.add(nextIdx);
        unawaited(_appendScrollChapter(nextIdx, epoch));
      }
    }

    // 接近顶部：静默预加载并无缝拼接上一章到 center 上方（零跳动）
    final firstIdx =
        _scrollBefore.isEmpty ? _scrollBaseChapter : _scrollBefore.last;
    if (firstIdx > 0 &&
        pos.pixels - pos.minScrollExtent < _scrollExtendThreshold) {
      final prevIdx = firstIdx - 1;
      if (!_scrollLoadingChapters.contains(prevIdx)) {
        _scrollLoadingChapters.add(prevIdx);
        unawaited(_prependScrollChapter(prevIdx, epoch));
      }
    }
  }

  Future<void> _appendScrollChapter(int chapterIdx, int epoch) async {
    try {
      await _ensureChapterLoaded(chapterIdx, epoch);
      if (!mounted || epoch != _loadEpoch) return;
      if (_scrollAfter.contains(chapterIdx)) return;
      setState(() => _scrollAfter.add(chapterIdx));
    } catch (_) {
      // 预加载失败不打断当前阅读
    } finally {
      _scrollLoadingChapters.remove(chapterIdx);
    }
  }

  Future<void> _prependScrollChapter(int chapterIdx, int epoch) async {
    try {
      await _ensureChapterLoaded(chapterIdx, epoch);
      if (!mounted || epoch != _loadEpoch) return;
      if (_scrollBefore.contains(chapterIdx)) return;
      setState(() => _scrollBefore.add(chapterIdx));
    } catch (_) {
      // 预加载失败不打断当前阅读
    } finally {
      _scrollLoadingChapters.remove(chapterIdx);
    }
  }

  void _syncActiveScrollChapter() {
    if (_settings.mode != ReaderMode.scroll || !_scrollRestored) return;
    final viewportTop = _viewportTopGlobal();
    if (viewportTop == null) return;
    final probeY = viewportTop + 28.0;

    final ordered = <int>[..._scrollBefore.reversed, ..._scrollAfter];
    int? active;
    for (final idx in ordered) {
      final obj = _scrollChapterKeys[idx]?.currentContext?.findRenderObject();
      if (obj is! RenderBox || !obj.hasSize) continue;
      final top = obj.localToGlobal(Offset.zero).dy;
      final bottom = top + obj.size.height;
      if (top <= probeY && bottom > probeY) {
        active = idx;
        break;
      }
      if (top <= probeY) {
        active = idx;
      }
    }
    if (active != null && active != _chapterIndex) {
      setState(() => _chapterIndex = active!);
    }
  }

  int _currentCharOffset() {
    if (_settings.mode == ReaderMode.scroll) {
      final chapterText = _displayChapterText(_chapterIndex);
      if (chapterText.isEmpty) return 0;
      if (!_scrollController.hasClients || !_scrollRestored) {
        return (_pendingOffset ?? _lastKnownOffset).clamp(0, chapterText.length);
      }
      final obj =
          _scrollChapterKeys[_chapterIndex]?.currentContext?.findRenderObject();
      if (_chapterIndex == _scrollBaseChapter &&
          obj is RenderBox &&
          obj.attached &&
          obj.hasSize &&
          obj.size.height > 0) {
        final ratio =
            (_scrollController.position.pixels / obj.size.height).clamp(0.0, 1.0);
        return (ratio * chapterText.length).round().clamp(0, chapterText.length);
      }
      final viewportTop = _viewportTopGlobal();
      if (viewportTop != null &&
          obj is RenderBox &&
          obj.attached &&
          obj.hasSize &&
          obj.size.height > 0) {
        final top = obj.localToGlobal(Offset.zero).dy;
        final ratio = ((viewportTop - top) / obj.size.height).clamp(0.0, 1.0);
        return (ratio * chapterText.length).round().clamp(0, chapterText.length);
      }
      return _lastKnownOffset.clamp(0, chapterText.length);
    }
    if (_pages.isEmpty || _pageIndex >= _pages.length) {
      return _pendingOffset ?? _lastKnownOffset;
    }
    return _pages[_pageIndex].start;
  }

  void _scheduleScrollSave() {
    if (!_scrollRestored) return;
    _syncActiveScrollChapter();
    _maybeExtendScrollWindow();
    _lastKnownOffset = _currentCharOffset();
    _scrollSaveTimer?.cancel();
    _scrollSaveTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) unawaited(_saveProgress());
    });
  }

  void _scrollPage(double direction, double viewportHeight) {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final step = (viewportHeight * 0.8).clamp(100.0, viewportHeight);
    final target = (pos.pixels + direction * step)
        .clamp(pos.minScrollExtent, pos.maxScrollExtent);
    if ((target - pos.pixels).abs() < 1) return;
    unawaited(_scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    ));
  }

  // ---------- 进度 ----------

  Future<void> _saveProgress({
    int? chapterIdx,
    int? charOffset,
    String? chapterTextOverride,
  }) async {
    if (_chapters.isEmpty || _loading || _error != null) return;
    final idx = (chapterIdx ?? _chapterIndex).clamp(0, _chapters.length - 1);
    final offset = charOffset ?? _currentCharOffset();
    final chapter = _chapters[idx];
    final text = chapterTextOverride ?? _chapterTextAt(idx);
    final anchor = ReadingPosition.extractAnchor(text, offset);
    try {
      await widget.db
          .into(widget.db.readingProgressEntries)
          .insertOnConflictUpdate(
            ReadingProgressEntriesCompanion.insert(
              bookId: drift.Value(_bookId),
              chapterIdx: idx,
              charOffset: offset,
              anchorChapterTitle: drift.Value(chapter.title),
              anchorText: drift.Value(anchor),
              updatedAt: DateTime.now(),
            ),
          );
      await (widget.db.update(widget.db.books)
            ..where((t) => t.id.equals(_bookId)))
          .write(BooksCompanion(lastReadAt: drift.Value(DateTime.now())));
    } catch (_) {
      // 进度写失败不能打断阅读本身。
    }
  }

  Future<void> _persistSettings() async {
    try {
      for (final entry in _settings.toMap().entries) {
        await widget.db.into(widget.db.settings).insertOnConflictUpdate(
              SettingsCompanion.insert(key: entry.key, value: entry.value),
            );
      }
    } catch (_) {
      // 设置存不下也不该打断阅读。
    }
  }

  // ---------- 交互 ----------

  void _toggleChrome() {
    setState(() => _chromeVisible = !_chromeVisible);
    SystemChrome.setEnabledSystemUIMode(
      _chromeVisible ? SystemUiMode.edgeToEdge : SystemUiMode.immersiveSticky,
    );
  }

  void _handleTap(double dx, double width, double height) {
    if (width <= 0) return;
    final edge = width * _turnZoneRatio;
    if (dx < edge) {
      if (_settings.mode == ReaderMode.scroll) {
        _scrollPage(-1, height);
      } else {
        _pageTurn(-1);
      }
    } else if (dx > width - edge) {
      if (_settings.mode == ReaderMode.scroll) {
        _scrollPage(1, height);
      } else {
        _pageTurn(1);
      }
    } else {
      _toggleChrome();
    }
  }

  void _pageTurn(int delta) {
    if (_pages.isEmpty) return;
    final target = _pageIndex + delta;
    if (target >= 0 && target < _pages.length) {
      final controller = _controller;
      if (controller != null && controller.hasClients) {
        unawaited(controller.animateToPage(
          target,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        ));
      } else {
        setState(() => _pageIndex = target);
      }
      return;
    }
    if (delta > 0 && _chapterIndex < _chapters.length - 1) {
      unawaited(_jumpToChapter(_chapterIndex + 1));
    } else if (delta < 0 && _chapterIndex > 0) {
      unawaited(_jumpToChapter(_chapterIndex - 1, toLastPage: true));
    }
  }

  Future<void> _jumpToChapter(int index, {bool toLastPage = false}) async {
    if (index < 0 || index >= _chapters.length) return;
    _scrollSaveTimer?.cancel();
    _edgeOverscroll = 0;
    _edgeSwitchTriggered = false;
    final epoch = _loadEpoch;
    final cached = _cachedChapterText(index);

    setState(() {
      _chapterIndex = index;
      _pages = const []; // 立即清空，防止用旧章 PageSlot 切片新章正文
      _layoutKey = null;
      _pendingOffset = toLastPage ? 1 << 30 : 0;
      _lastKnownOffset = 0;
      _resetScrollWindow(index);
      _loadingChapter = cached == null;
      if (_settings.mode == ReaderMode.paged) {
        _controller?.dispose();
        _controller = null;
      }
    });

    if (cached == null) {
      try {
        await _ensureChapterLoaded(index, epoch);
        if (!mounted || epoch != _loadEpoch || _chapterIndex != index) return;
        setState(() {
          _loadingChapter = false;
          _layoutKey = null;
        });
      } catch (e) {
        if (!mounted || epoch != _loadEpoch) return;
        setState(() {
          _loadingChapter = false;
          _error = '读取章节失败：$e';
        });
        return;
      }
    }
    _prefetchAdjacent(index, epoch);
  }

  Future<void> _openCatalog() async {
    final palette = _palette;
    final picked = await showCatalogSheet(
      context,
      chapters: _chapters,
      currentIndex: _chapterIndex,
      background: palette.background,
      foreground: palette.foreground,
      secondary: palette.secondary,
    );
    if (!mounted || picked == null || picked == _chapterIndex) return;
    await _jumpToChapter(picked);
  }

  Future<void> _openSettings(ReaderSettingsSection section) async {
    await showReaderSettingsSheet(
      context,
      current: _settings,
      section: section,
      currentEncoding: _book.encoding,
      onChanged: _applySettings,
      onEncodingChanged:
          widget.textLoader == null ? _changeEncoding : _changeEncodingOnly,
    );
  }

  Future<void> _changeEncodingOnly(String encoding) async {
    await BookService.updateEncoding(widget.db, _bookId, encoding);
    await _load();
  }

  Future<void> _changeEncoding(String encoding) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bytes = await readBookBytes(_book);
      await BookImporter(widget.db).reindexWithEncoding(_bookId, bytes, encoding);
      if (!mounted) return;
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '切换编码失败：$e';
      });
    }
  }

  void _applySettings(ReaderSettings next) {
    if (next == _settings) return;
    final repaginate = next.fontSize != _settings.fontSize ||
        next.lineHeight != _settings.lineHeight ||
        next.letterSpacing != _settings.letterSpacing ||
        next.paragraphSpacing != _settings.paragraphSpacing ||
        next.horizontalMargin != _settings.horizontalMargin ||
        next.font != _settings.font ||
        next.layoutStyle != _settings.layoutStyle ||
        next.firstLineIndent != _settings.firstLineIndent ||
        next.mode != _settings.mode;

    final preserveOffset =
        next.mode != _settings.mode ? _currentCharOffset() : null;

    setState(() {
      _settings = next;
      if (preserveOffset != null) {
        _pendingOffset = preserveOffset;
        _lastKnownOffset = preserveOffset;
        _resetScrollWindow(_chapterIndex);
      }
      if (repaginate) {
        _layoutKey = null;
        if (next.mode == ReaderMode.paged) {
          _controller?.dispose();
          _controller = null;
        }
      }
    });
    unawaited(_persistSettings());
  }

  // ---------- UI ----------

  Widget _message(String text, ReaderPalette palette) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.foreground),
          ),
        ),
      );

  AppBar _buildAppBar(ReaderPalette palette) {
    return AppBar(
      backgroundColor: palette.background,
      foregroundColor: palette.foreground,
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: palette.divider, width: 0.8)),
      leading: IconButton(
        tooltip: '返回',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      title: Text(
        _book.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildBottomBar(ReaderPalette palette) {
    final pageText = _settings.mode == ReaderMode.scroll
        ? '滚动'
        : (_pages.isEmpty ? '…' : '${_pageIndex + 1}/${_pages.length} 页');
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          color: palette.background,
          border: Border(top: BorderSide(color: palette.divider, width: 0.8)),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: '目录',
              color: palette.foreground,
              onPressed: _openCatalog,
              icon: const Icon(Icons.format_list_bulleted),
            ),
            IconButton(
              tooltip: '字体',
              color: palette.foreground,
              onPressed: () => _openSettings(ReaderSettingsSection.typography),
              icon: const Icon(Icons.text_fields),
            ),
            IconButton(
              tooltip: '设置',
              color: palette.foreground,
              onPressed: () => _openSettings(ReaderSettingsSection.reading),
              icon: const Icon(Icons.tune),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                '$pageText · 第 ${_chapterIndex + 1}/${_chapters.length} 章',
                style: TextStyle(fontSize: 12, color: palette.secondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;

    if (_loading) {
      return Scaffold(
        backgroundColor: palette.background,
        appBar: _buildAppBar(palette),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: palette.background,
        appBar: _buildAppBar(palette),
        body: _message(_error!, palette),
      );
    }
    if (_chapters.isEmpty) {
      return Scaffold(
        backgroundColor: palette.background,
        appBar: _buildAppBar(palette),
        body: _message('这本书没有可读章节', palette),
      );
    }

    final scaler = MediaQuery.textScalerOf(context);
    return Scaffold(
      backgroundColor: palette.background,
      appBar: _chromeVisible ? _buildAppBar(palette) : null,
      // SafeArea 与极简纸书书眉/页脚位于 LayoutBuilder 外层，
      // 保证分页测量高度与真实正文可用区域严格一致。
      body: SafeArea(
        top: true,
        bottom: true,
        child: Column(
          children: [
            if (!_chromeVisible) _buildPaperHeader(palette),
            Expanded(
              key: const ValueKey('reader_body'),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) => _handleTap(
                      details.localPosition.dx,
                      constraints.maxWidth,
                      constraints.maxHeight,
                    ),
                    child: _loadingChapter
                        ? const Center(child: CircularProgressIndicator())
                        : (_settings.mode == ReaderMode.paged
                            ? _buildPaged(scaler, palette, constraints)
                            : _buildScroll(scaler, palette)),
                  );
                },
              ),
            ),
            if (!_chromeVisible) _buildPaperFooter(palette),
          ],
        ),
      ),
      bottomNavigationBar: _chromeVisible ? _buildBottomBar(palette) : null,
    );
  }

  /// 极简纸质书顶部书眉（淡墨当前章节名）。
  Widget _buildPaperHeader(ReaderPalette palette) {
    final title = _chapters[_chapterIndex].title;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: palette.secondary.withValues(alpha: 0.72),
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  /// 极简纸质书底部页脚（左：章节进度，右：当前页码）。
  Widget _buildPaperFooter(ReaderPalette palette) {
    final subtle = TextStyle(
      fontSize: 11,
      color: palette.secondary.withValues(alpha: 0.72),
    );
    final rightLabel = _settings.mode == ReaderMode.scroll
        ? '${((_chapterIndex + 1) / _chapters.length * 100).round()}%'
        : (_pages.isEmpty ? '' : '${_pageIndex + 1} / ${_pages.length}');
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
      child: Row(
        children: [
          Text('第 ${_chapterIndex + 1}/${_chapters.length} 章', style: subtle),
          const Spacer(),
          if (rightLabel.isNotEmpty) Text(rightLabel, style: subtle),
        ],
      ),
    );
  }

  bool _handleEdgeBoundaryNotification(
    ScrollNotification notification, {
    required double threshold,
  }) {
    if (_loadingChapter || _chapters.length <= 1) return false;
    if (_settings.mode == ReaderMode.scroll && !_scrollRestored) return false;

    if (notification is ScrollStartNotification) {
      _edgeOverscroll = 0;
      _edgeSwitchTriggered = false;
      return false;
    }

    if (notification is ScrollEndNotification) {
      _edgeOverscroll = 0;
      _edgeSwitchTriggered = false;
      return false;
    }

    if (_edgeSwitchTriggered) return false;

    // Android 默认 ClampingScrollPhysics：滑到边缘继续拖动时触发 OverscrollNotification。
    if (notification is OverscrollNotification &&
        notification.dragDetails != null) {
      _edgeOverscroll += notification.overscroll;
      if (_edgeOverscroll >= threshold && _chapterIndex < _chapters.length - 1) {
        _edgeSwitchTriggered = true;
        unawaited(_jumpToChapter(_chapterIndex + 1));
      } else if (_edgeOverscroll <= -threshold && _chapterIndex > 0) {
        _edgeSwitchTriggered = true;
        unawaited(_jumpToChapter(_chapterIndex - 1, toLastPage: true));
      }
      return false;
    }

    // 兼容 BouncingScrollPhysics（iOS/桌面或回弹物理）：越界超过阈值即切换。
    if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null) {
      final m = notification.metrics;
      if (m.pixels > m.minScrollExtent + 4 && m.pixels < m.maxScrollExtent - 4) {
        _edgeOverscroll = 0;
      } else if (m.pixels > m.maxScrollExtent + threshold &&
          _chapterIndex < _chapters.length - 1) {
        _edgeSwitchTriggered = true;
        unawaited(_jumpToChapter(_chapterIndex + 1));
      } else if (m.pixels < m.minScrollExtent - threshold &&
          _chapterIndex > 0) {
        _edgeSwitchTriggered = true;
        unawaited(_jumpToChapter(_chapterIndex - 1, toLastPage: true));
      }
    }
    return false;
  }

  Widget _buildPaged(
    TextScaler scaler,
    ReaderPalette palette,
    BoxConstraints constraints,
  ) {
    _schedulePaginate(constraints.maxWidth, constraints.maxHeight, scaler);
    if (_pages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final chapterText = _displayChapterText(_chapterIndex);
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) => _handleEdgeBoundaryNotification(
        notification,
        threshold: _pagedSwipeThreshold,
      ),
      child: PageView.builder(
        controller: _controller,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _pages.length,
        onPageChanged: (page) {
          _lastKnownOffset = _pages[page].start;
          setState(() => _pageIndex = page);
          unawaited(_saveProgress());
        },
        itemBuilder: (context, index) {
          final slot = _pages[index];
          final start = slot.start.clamp(0, chapterText.length);
          final end = slot.end.clamp(start, chapterText.length);
          final slice = chapterText.substring(start, end);
          final continuesToNextPage =
              end < chapterText.length && !slice.endsWith('\n');
          final startsNewParagraph =
              start == 0 || chapterText[start - 1] == '\n';
          return Padding(
            padding: _padding,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: double.infinity,
                child: _settings.layoutStyle == ReaderLayoutStyle.cnBook
                    ? CnBookJustifiedText(
                        text: slice,
                        style: _styleFor(palette),
                        textScaler: scaler,
                        paragraphSpacing: _settings.paragraphSpacing,
                        firstLineIndent: _settings.firstLineIndent,
                        chapterTitle: start == 0
                            ? _chapters[_chapterIndex].title
                            : null,
                        indentFirstParagraph: startsNewParagraph,
                        justifyLastLine: continuesToNextPage,
                      )
                    : CjkJustifiedText(
                        text: slice,
                        style: _styleFor(palette),
                        textScaler: scaler,
                        paragraphSpacing: _settings.paragraphSpacing,
                        justifyLastLine: continuesToNextPage,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScrollChapterBlock(
    int chapterIdx,
    TextScaler scaler,
    ReaderPalette palette,
  ) {
    final chapter = _chapters[chapterIdx];
    final text = _displayChapterText(chapterIdx);
    final isFirstBookChapter = chapterIdx == 0;
    final isLastBookChapter = chapterIdx == _chapters.length - 1;
    return KeyedSubtree(
      key: _keyForScrollChapter(chapterIdx),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _padding.left,
          isFirstBookChapter ? _padding.top : 8,
          _padding.right,
          isLastBookChapter ? 36 : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isFirstBookChapter) ...[
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: palette.divider,
                        thickness: 0.8,
                        height: 1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '第 ${chapterIdx + 1}/${_chapters.length} 章',
                        style: TextStyle(
                          fontSize: 11,
                          color: palette.secondary.withValues(alpha: 0.78),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: palette.divider,
                        thickness: 0.8,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (!text.trimLeft().startsWith(chapter.title.trim()))
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  chapter.title,
                  style: _styleFor(palette).copyWith(
                    fontSize: _settings.fontSize + 2,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                  textScaler: scaler,
                ),
              ),
            if (_settings.layoutStyle == ReaderLayoutStyle.cnBook)
              CnBookJustifiedText(
                text: text,
                style: _styleFor(palette),
                textScaler: scaler,
                paragraphSpacing: _settings.paragraphSpacing,
                firstLineIndent: _settings.firstLineIndent,
                chapterTitle: chapter.title,
              )
            else
              CjkJustifiedText(
                text: text,
                style: _styleFor(palette),
                textScaler: scaler,
                paragraphSpacing: _settings.paragraphSpacing,
              ),
            if (isLastBookChapter) ...[
              const SizedBox(height: 28),
              Center(
                child: Text(
                  '— 全书完 —',
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.secondary.withValues(alpha: 0.75),
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScroll(TextScaler scaler, ReaderPalette palette) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _restoreScrollIfNeeded();
    });
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollEndNotification) {
          _scrollSaveTimer?.cancel();
          _syncActiveScrollChapter();
          _maybeExtendScrollWindow();
          _lastKnownOffset = _currentCharOffset();
          unawaited(_saveProgress());
        } else if (notification is ScrollUpdateNotification) {
          _scheduleScrollSave();
        }
        return false;
      },
      child: CustomScrollView(
        key: _scrollViewportKey,
        controller: _scrollController,
        center: _scrollCenterKey,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) =>
                  _buildScrollChapterBlock(_scrollBefore[i], scaler, palette),
              childCount: _scrollBefore.length,
            ),
          ),
          SliverList(
            key: _scrollCenterKey,
            delegate: SliverChildBuilderDelegate(
              (context, i) =>
                  _buildScrollChapterBlock(_scrollAfter[i], scaler, palette),
              childCount: _scrollAfter.length,
            ),
          ),
        ],
      ),
    );
  }
}
