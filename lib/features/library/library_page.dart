import 'dart:async';

import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/data/book_filter.dart';
import '../../core/data/database.dart';
import '../../core/data/random_book_picker.dart';
import '../../core/import/book_importer.dart';
import '../../core/import/file_source.dart';
import '../../core/tagging/tag_models.dart';
import '../reader/reader_page.dart';
import '../settings/settings_page.dart';
import '../tagging/pending_review_page.dart';
import 'book_cover.dart';
import 'filter_sheet.dart';
import 'tag_sheet.dart';

/// 书库页：导入 + 分页列表 + 继续阅读 + 手动打标 + 包含/排除/未归类筛选 + DB 搜索 + 随机挑一本 + 移出书库。
///
/// 通过 Riverpod 读取 `databaseProvider` 与 `directoryPickerProvider`，不再硬编码 Android SAF。
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key, this.readerTextLoader});

  /// 测试用：注入阅读页文本加载器，避免 widget 测试等真实 IO/isolate。
  final BookTextLoader? readerTextLoader;

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final RandomBookPicker _picker = RandomBookPicker();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  Timer? _tagRefreshDebounce;
  bool _busy = false;
  bool _searching = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _tagRefreshDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      unawaited(ref.read(libraryControllerProvider.notifier).loadMore());
    }
  }

  String _tagName(List<Tag> allTags, int id) {
    for (final tag in allTags) {
      if (tag.id == id) return tag.name;
    }
    return '未知标签';
  }

  void _exitSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() => _searching = false);
    ref.read(librarySearchProvider.notifier).clear();
  }

  Future<bool> _ensureAllFilesPermission(DirectoryPicker picker) async {
    if (await picker.hasAllFilesPermission()) return true;
    if (!mounted) return false;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('需要「所有文件访问」权限'),
        content: const Text(
          'Android 11 及以上系统出于隐私保护，限制普通文件选择器直接访问 Download 根目录。\n\n'
          '授予「所有文件访问」权限后，极简阅读器即可直接扫描您手机 Download 文件夹里的电子书。\n\n'
          '隐私承诺：本应用完全本地运行，仅在您主动扫描或阅读时读取所选目录中的 .txt 文件，不会上传或收集任何个人文件。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('暂不开启'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('去授权'),
          ),
        ],
      ),
    );
    if (proceed != true || !mounted) return false;
    final granted = await picker.requestAllFilesPermission();
    if (!granted && mounted) {
      setState(
        () => _status = '未授予所有文件访问权限；也可改用「选择其他文件夹」导入子目录',
      );
    }
    return granted;
  }

  Future<String?> _showImportChoiceSheet({
    required String? saved,
    required bool supportsDownload,
  }) {
    final savedSubtitle = saved == null
        ? null
        : (saved.startsWith('content://')
            ? '重新扫描上次授权的文件夹'
            : '重新扫描上次目录（Download）');
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  '导入书库',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              if (saved != null)
                ListTile(
                  leading: const Icon(Icons.refresh),
                  title: const Text('扫描上次的目录'),
                  subtitle: Text(savedSubtitle!),
                  onTap: () => Navigator.pop(ctx, 'saved'),
                ),
              if (supportsDownload)
                ListTile(
                  leading: const Icon(Icons.download_for_offline_outlined),
                  title: const Text('扫描手机 Download 文件夹'),
                  subtitle: const Text('直接扫描系统下载目录中的所有 .txt 电子书'),
                  onTap: () => Navigator.pop(ctx, 'download'),
                ),
              ListTile(
                leading: const Icon(Icons.create_new_folder_outlined),
                title: const Text('选择其他文件夹（SAF）'),
                subtitle: const Text('无需所有文件权限，适合独立的电子书子文件夹'),
                onTap: () => Navigator.pop(ctx, 'saf'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _import() async {
    final picker = ref.read(directoryPickerProvider);
    if (picker == null) {
      setState(() => _status = '当前平台暂不支持文件夹导入');
      return;
    }

    String? dirId;
    try {
      final saved = await picker.savedDirectory();
      if (!mounted) return;
      if (picker.supportsDownloadDirectory || saved != null) {
        final choice = await _showImportChoiceSheet(
          saved: saved,
          supportsDownload: picker.supportsDownloadDirectory,
        );
        if (choice == null || !mounted) return;
        if (choice == 'saved' && saved != null) {
          if (!saved.startsWith('content://') &&
              picker.supportsDownloadDirectory) {
            final ok = await _ensureAllFilesPermission(picker);
            if (!ok || !mounted) return;
          }
          dirId = saved;
        } else if (choice == 'download') {
          final ok = await _ensureAllFilesPermission(picker);
          if (!ok || !mounted) return;
          dirId = await picker.downloadDirectory();
          if (dirId == null && mounted) {
            setState(() => _status = '未找到手机 Download 文件夹');
            return;
          }
        } else {
          dirId = await picker.pickDirectory();
        }
      } else {
        dirId = await picker.pickDirectory();
      }
    } on MissingPluginException {
      if (mounted) setState(() => _status = '当前平台暂不支持文件夹导入');
      return;
    } catch (e) {
      if (mounted) setState(() => _status = '选择目录失败：$e');
      return;
    }
    if (dirId == null || !mounted) return;

    setState(() {
      _busy = true;
      _status = '正在扫描目录…';
    });
    try {
      final db = ref.read(databaseProvider);
      final report = await BookImporter(db).importFrom(
        picker.openSource(dirId),
        onProgress: (done, total) {
          if (mounted) setState(() => _status = '导入中 $done/$total');
        },
      );
      var summary = _summary(report);
      if (report.addedBookIds.isNotEmpty) {
        final config = await ref.read(taggingConfigProvider.future);
        if (config.hasApiKey && config.autoTagOnImport) {
          final worker = ref.read(tagQueueWorkerProvider);
          final enqueued = await worker.enqueueBooks(report.addedBookIds);
          if (enqueued > 0) {
            unawaited(worker.start());
            summary = '$summary · 已加入后台打标';
          }
        }
      }
      if (mounted) setState(() => _status = summary);
      await ref.read(libraryControllerProvider.notifier).refresh();
    } catch (e) {
      if (mounted) setState(() => _status = '导入失败：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openBook(Book book) async {
    final db = ref.read(databaseProvider);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReaderPage(
          db: db,
          book: book,
          textLoader: widget.readerTextLoader,
        ),
      ),
    );
    if (mounted) {
      await ref.read(libraryControllerProvider.notifier).refresh();
    }
  }

  Future<void> _openTags(Book book) async {
    final db = ref.read(databaseProvider);
    var changed = false;
    await showTagSheet(
      context,
      db: db,
      book: book,
      onChanged: () => changed = true,
    );
    if (changed && mounted) {
      await ref.read(libraryControllerProvider.notifier).refresh();
    }
  }

  Future<void> _openFilter(List<Tag> allTags) async {
    final current = ref.read(libraryFilterProvider);
    final result = await showFilterSheet(
      context,
      tags: allTags,
      current: current,
    );
    if (!mounted || result == null || result == current) return;
    _picker.reset();
    ref.read(libraryFilterProvider.notifier).setFilter(result);
  }

  Future<void> _randomPick() async {
    final db = ref.read(databaseProvider);
    final filter = ref.read(libraryFilterProvider);
    final query = ref.read(librarySearchProvider);
    final ids = await BookQueries.matchingIds(db, filter: filter, query: query);
    final picked = _picker.pick(ids);
    if (picked == null || !mounted) return;
    final rows = await (db.select(db.books)
          ..where((t) => t.id.equals(picked))
          ..limit(1))
        .get();
    if (rows.isEmpty || !mounted) return;
    await _openBook(rows.first);
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
    );
    if (mounted) {
      await ref.read(libraryControllerProvider.notifier).refresh();
    }
  }

  Future<void> _openPendingReview() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PendingReviewPage()),
    );
    if (mounted) {
      await ref.read(libraryControllerProvider.notifier).refresh();
    }
  }

  void _scheduleTagRefresh() {
    _tagRefreshDebounce?.cancel();
    _tagRefreshDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      // 在阅读页前台时不触发书库列表查询，退出阅读页时会统一 refresh，避免影响翻页流畅度。
      if (ModalRoute.of(context)?.isCurrent != true) return;
      unawaited(ref.read(libraryControllerProvider.notifier).refresh());
    });
  }

  void _clearFilter() {
    _picker.reset();
    ref.read(libraryFilterProvider.notifier).clear();
  }

  String _summary(ImportReport report) {
    final parts = <String>[
      if (report.addedCount > 0) '新增 ${report.addedCount} 本',
      if (report.count(ImportStatus.duplicate) > 0)
        '重复 ${report.count(ImportStatus.duplicate)} 本已跳过',
      if (report.count(ImportStatus.unchanged) > 0)
        '未变化 ${report.count(ImportStatus.unchanged)} 本',
      if (report.count(ImportStatus.failed) > 0)
        '失败 ${report.count(ImportStatus.failed)} 本',
      if (report.count(ImportStatus.unsupported) > 0)
        '不支持 ${report.count(ImportStatus.unsupported)} 个',
    ];
    if (parts.isEmpty) return '没有扫描到 txt 文件';
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filter = ref.watch(libraryFilterProvider);
    final query = ref.watch(librarySearchProvider);
    final asyncSnap = ref.watch(libraryControllerProvider);
    final snap = asyncSnap.value ?? const LibrarySnapshot();

    ref.listen<AsyncValue<TagQueueSnapshot>>(tagQueueSnapshotProvider,
        (prev, next) {
      final p = prev?.value;
      final n = next.value;
      if (n == null) return;
      final doneChanged = p != null && n.done != p.done;
      final finished = p != null && p.isRunning && !n.isRunning;
      if (doneChanged || finished) {
        _scheduleTagRefresh();
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: _searching
            ? IconButton(
                tooltip: '退出搜索',
                icon: const Icon(Icons.arrow_back),
                onPressed: _exitSearch,
              )
            : null,
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: '搜索书名或作者',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  _searchDebounce?.cancel();
                  _searchDebounce = Timer(
                    const Duration(milliseconds: 120),
                    () {
                      if (mounted) {
                        ref.read(librarySearchProvider.notifier).setQuery(value);
                      }
                    },
                  );
                },
              )
            : const Text('极简阅读器'),
        actions: _searching
            ? [
                if (query.isNotEmpty || _searchController.text.isNotEmpty)
                  IconButton(
                    tooltip: '清除搜索',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _searchDebounce?.cancel();
                      _searchController.clear();
                      ref.read(librarySearchProvider.notifier).clear();
                    },
                  ),
              ]
            : [
                IconButton(
                  tooltip: '搜索',
                  icon: const Icon(Icons.search),
                  onPressed: () => setState(() => _searching = true),
                ),
                IconButton(
                  tooltip: '随机挑一本',
                  icon: const Icon(Icons.casino_outlined),
                  onPressed: (_busy || snap.books.isEmpty) ? null : _randomPick,
                ),
                IconButton(
                  tooltip: '导入文件夹',
                  icon: const Icon(Icons.create_new_folder_outlined),
                  onPressed: _busy ? null : _import,
                ),
                IconButton(
                  tooltip: '设置',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: _openSettings,
                ),
              ],
      ),
      body: Column(
        children: [
          if (_busy || asyncSnap.isLoading) const LinearProgressIndicator(),
          _TagQueueBanner(onOpenSettings: _openSettings),
          if (_status != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(_status!, style: theme.textTheme.bodySmall),
              ),
            ),
          _buildFilterBar(theme, filter, snap.allTags, snap.pendingReviewCount),
          if (snap.lastRead != null) _buildContinueCard(theme, snap),
          Expanded(
            child: asyncSnap.hasError
                ? Center(child: Text('加载书库失败：${asyncSnap.error}'))
                : (snap.books.isEmpty && !asyncSnap.isLoading
                    ? _buildEmpty(theme, filter, query)
                    : _buildList(theme, snap)),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueCard(ThemeData theme, LibrarySnapshot snap) {
    final book = snap.lastRead!;
    final progress = snap.progressByBook[book.id];
    final chapterHint = progress == null
        ? '点击继续阅读'
        : '读到第 ${progress.chapterIdx + 1}/${book.chapterCount} 章';
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _busy ? null : () => _openBook(book),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                BookCover(title: book.title, width: 32, height: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '继续阅读 · ${book.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        chapterHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: theme.colorScheme.secondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar(
    ThemeData theme,
    BookFilter filter,
    List<Tag> allTags,
    int pendingReviewCount,
  ) {
    final chips = <Widget>[
      if (pendingReviewCount > 0 && !filter.onlyPendingReview)
        ActionChip(
          avatar: Icon(
            Icons.rate_review_outlined,
            size: 16,
            color: theme.colorScheme.error,
          ),
          label: Text('待确认 $pendingReviewCount'),
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onPressed: _openPendingReview,
        ),
      if (filter.onlyUncategorized)
        const Chip(
          label: Text('未归类'),
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      if (filter.onlyPendingReview)
        const Chip(
          label: Text('待确认'),
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      for (final id in filter.includeTagIds)
        Chip(
          label: Text('包含·${_tagName(allTags, id)}'),
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      for (final id in filter.excludeTagIds)
        Chip(
          label: Text('排除·${_tagName(allTags, id)}'),
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 2, 8, 2),
      child: Row(
        children: [
          Expanded(
            child: chips.isEmpty
                ? Text('未筛选 · 长按书可打标', style: theme.textTheme.bodySmall)
                : Wrap(spacing: 6, runSpacing: 2, children: chips),
          ),
          if (filter.isNotEmpty)
            IconButton(
              tooltip: '清除筛选',
              icon: const Icon(Icons.filter_alt_off),
              onPressed: _clearFilter,
            ),
          ActionChip(
            avatar: const Icon(Icons.filter_list, size: 18),
            label: const Text('筛选'),
            onPressed: _busy ? null : () => _openFilter(allTags),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme, BookFilter filter, String query) {
    if (query.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text('没有找到「$query」相关的书', style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      );
    }
    if (filter.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.filter_alt_off,
                  size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text('没有符合筛选的书', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _clearFilter,
                child: const Text('清除筛选'),
              ),
            ],
          ),
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.library_books_outlined,
                size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text('书库是空的', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '点右上角选择放书的文件夹，导入后自动分章入库',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(ThemeData theme, LibrarySnapshot snap) {
    final extra = (snap.hasMore || snap.loadingMore) ? 1 : 0;
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
      itemCount: snap.books.length + extra,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index >= snap.books.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        final book = snap.books[index];
        final tags = snap.tagNames[book.id] ?? const <String>[];
        final progress = snap.progressByBook[book.id];
        final progressLabel = progress == null
            ? ''
            : ' · 第 ${progress.chapterIdx + 1}/${book.chapterCount} 章';
        final visibleTags = tags.length > 5 ? tags.sublist(0, 5) : tags;
        final extraTagCount = tags.length - visibleTags.length;

        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _openBook(book),
            onLongPress: () => _openTags(book),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BookCover(title: book.title),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                book.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (book.tagReviewPending)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.errorContainer,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '待确认',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onErrorContainer,
                                    fontSize: 10,
                                  ),
                                ),
                              )
                            else
                              Text(
                                book.format.toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.secondary,
                                  letterSpacing: 0.5,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${book.author ?? '未知作者'} · ${book.chapterCount} 章 · '
                          '${book.wordCount} 字 · ${book.encoding}$progressLabel',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        if (visibleTags.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 5,
                            runSpacing: 4,
                            children: [
                              for (final tag in visibleTags)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    tag,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              if (extraTagCount > 0)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Text(
                                    '+$extraTagCount',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.secondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 书库顶部打标进度条：独立监听 `tagQueueSnapshotProvider`，不触发列表与阅读页重建。
class _TagQueueBanner extends ConsumerWidget {
  const _TagQueueBanner({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(tagQueueSnapshotProvider).value;
    if (snap == null || !snap.hasActivity) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final percent = (snap.progress * 100).round();
    final String label;
    if (snap.pausedForAuth) {
      label = '打标已暂停（API Key 无效或无权限）';
    } else if (snap.isRunning) {
      final bookPart = snap.currentBookTitle != null
          ? ' · 《${snap.currentBookTitle}》'
          : '';
      label = '后台打标 ${snap.done}/${snap.total}（$percent%）'
          ' · 进行中 ${snap.running}'
          '${snap.failed > 0 ? ' · 失败 ${snap.failed}' : ''}$bookPart';
    } else if (snap.pending > 0) {
      label = '后台打标 ${snap.done}/${snap.total} · 待处理 ${snap.pending}（未运行）';
    } else {
      label = '打标完成，失败 ${snap.failed} 本';
    }

    final indeterminate = snap.isRunning && snap.finished == 0;
    final showErrorSub = (snap.lastError ?? '').isNotEmpty &&
        (snap.pausedForAuth || snap.failed > 0 || !snap.isRunning);

    return Material(
      color: snap.pausedForAuth
          ? theme.colorScheme.errorContainer
          : theme.colorScheme.surfaceContainerHighest,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: snap.pausedForAuth
                              ? theme.colorScheme.onErrorContainer
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (showErrorSub)
                        Text(
                          snap.lastError!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: snap.pausedForAuth
                                ? theme.colorScheme.onErrorContainer
                                : theme.colorScheme.error,
                          ),
                        ),
                    ],
                  ),
                ),
                if (snap.pausedForAuth)
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: onOpenSettings,
                    child: const Text('去设置'),
                  )
                else if (snap.pending > 0 && !snap.isRunning)
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () async {
                      final worker = ref.read(tagQueueWorkerProvider);
                      await worker.start();
                    },
                    child: const Text('继续'),
                  )
                else if (snap.failed > 0 && !snap.isRunning)
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () async {
                      final worker = ref.read(tagQueueWorkerProvider);
                      await worker.retryFailed();
                      await worker.start();
                    },
                    child: const Text('重试'),
                  ),
                if (snap.isRunning)
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => ref.read(tagQueueWorkerProvider).stop(),
                    child: const Text('停止'),
                  ),
              ],
            ),
          ),
          if (snap.active > 0)
            LinearProgressIndicator(
              value: indeterminate ? null : snap.progress,
              minHeight: 4,
            ),
        ],
      ),
    );
  }
}
