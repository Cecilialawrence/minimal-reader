import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' as drift;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minimal_reader/core/data/database.dart';
import 'package:minimal_reader/core/import/txt_parser.dart';
import 'package:minimal_reader/core/reader/reader_settings.dart';
import 'package:minimal_reader/features/reader/reader_page.dart';
import 'package:minimal_reader/features/reader/text_painter_pager.dart';
import 'package:minimal_reader/platform/book_text_loader.dart';

void main() {
  late AppDatabase db;
  late Book book;
  late String cleanedText;
  late Uint8List bytes;

  setUp(() async {
    TextPainterPager.clearCache();
    db = AppDatabase.memory();

    final buffer = StringBuffer();
    for (var i = 1; i <= 3; i++) {
      buffer.writeln('第$i章 测试章节$i');
      buffer.writeln('这是第 $i 章的正文内容，主角继续往前走，' * 180);
    }
    bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
    cleanedText = decodeAndClean(bytes);
    final parsed = parseTxtBytes(bytes);

    final bookId = await db.into(db.books).insert(BooksCompanion.insert(
          title: '测试书',
          filePath: '/fake/book.txt',
          fileHash: 'hash',
          fileSize: bytes.length,
          format: 'txt',
          encoding: parsed.encodingLabel,
          chapterCount: drift.Value(parsed.chapters.length),
          addedAt: DateTime.now(),
          indexVersion: const drift.Value(2),
        ));

    for (var i = 0; i < parsed.chapters.length; i++) {
      final c = parsed.chapters[i];
      await db.into(db.chapters).insert(ChaptersCompanion.insert(
            bookId: bookId,
            idx: i,
            title: c.title,
            charStart: drift.Value(c.charStart),
            charEnd: drift.Value(c.charEnd),
            byteStart: c.byteStart,
            byteEnd: c.byteEnd,
          ));
    }

    book = await (db.select(db.books)..where((t) => t.id.equals(bookId)))
        .getSingle();
  });

  tearDown(() => db.close());

  Future<String> fakeLoader(Book _) async => cleanedText;

  Widget buildReader({bool chrome = true, Book? overrideBook}) => MaterialApp(
        home: ReaderPage(
          db: db,
          book: overrideBook ?? book,
          textLoader: fakeLoader,
          chromeVisibleAtStart: chrome,
        ),
      );

  String footerText(WidgetTester tester) {
    final finder = find.textContaining('页 · 第');
    expect(finder, findsOneWidget, reason: '底部工具栏必须显示页码');
    return tester.widget<Text>(finder).data!;
  }

  int pageNumber(WidgetTester tester) {
    final footer = footerText(tester);
    return int.parse(RegExp(r'^(\d+)/').firstMatch(footer)!.group(1)!);
  }

  int totalPages(WidgetTester tester) {
    final footer = footerText(tester);
    return int.parse(RegExp(r'/(\d+) 页').firstMatch(footer)!.group(1)!);
  }

  testWidgets('打开阅读页：显示书名、页码与工具栏', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();

    expect(find.text('测试书'), findsOneWidget);
    expect(footerText(tester), contains('第 1/3 章'));
    expect(find.byTooltip('目录'), findsOneWidget);
    expect(find.byTooltip('字体'), findsOneWidget);
    expect(find.byTooltip('设置'), findsOneWidget);
  });

  testWidgets('默认全屏沉浸：不显示工具栏，点中部呼出，再点收起', (tester) async {
    await tester.pumpWidget(buildReader(chrome: false));
    await tester.pumpAndSettle();
    expect(find.textContaining('页 · 第'), findsNothing);

    await tester.tapAt(const Offset(400, 300));
    await tester.pumpAndSettle();
    expect(find.textContaining('页 · 第'), findsOneWidget);

    await tester.tapAt(const Offset(400, 300));
    await tester.pumpAndSettle();
    expect(find.textContaining('页 · 第'), findsNothing);
  });

  testWidgets('三区点击：点右侧翻下一页，点左侧翻回上一页', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();
    expect(pageNumber(tester), 1);

    await tester.tapAt(const Offset(700, 300));
    await tester.pumpAndSettle();
    expect(pageNumber(tester), 2);

    await tester.tapAt(const Offset(100, 300));
    await tester.pumpAndSettle();
    expect(pageNumber(tester), 1);
  });

  testWidgets('翻到章末自动进入下一章', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();

    final pages = totalPages(tester);
    for (var i = 0; i < pages + 1; i++) {
      if (footerText(tester).contains('第 2/3 章')) break;
      await tester.tapAt(const Offset(700, 300));
      await tester.pumpAndSettle();
    }
    expect(footerText(tester), contains('第 2/3 章'));
  });

  testWidgets('分页模式：章末左滑自动进入下一章，章首右滑自动回到上一章末尾', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();

    // 翻到第 1 章最后一页
    final pages = totalPages(tester);
    for (var i = 1; i < pages; i++) {
      await tester.drag(find.byType(PageView), const Offset(-600, 0));
      await tester.pumpAndSettle();
    }
    expect(pageNumber(tester), pages);
    expect(footerText(tester), contains('第 1/3 章'));

    // 章末继续左滑 → 自动进入第 2 章第 1 页
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(footerText(tester), contains('第 2/3 章'));
    expect(pageNumber(tester), 1);

    // 第 2 章章首右滑 → 自动回到第 1 章最后一页
    await tester.drag(find.byType(PageView), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(footerText(tester), contains('第 1/3 章'));
    expect(pageNumber(tester), pages);
  });

  testWidgets('上下滚动模式：章末继续上滑自动进下一章，章首下拉自动回上一章末尾', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('上下滚动'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.textContaining('滚动 · 第 1/3 章'), findsOneWidget);

    // 连续滚动模式：第 2 章已无缝拼接在下方，平滑下滑即可自然进入第 2 章
    final scrollable = tester.widget<CustomScrollView>(
      find.byType(CustomScrollView),
    );
    final controller = scrollable.controller!;
    expect(controller.position.maxScrollExtent, greaterThan(400));

    // 平滑持续向下滚动直至进入第 2 章
    for (var i = 0; i < 8; i++) {
      if (find.textContaining('滚动 · 第 2/3 章').evaluate().isNotEmpty) break;
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('滚动 · 第 2/3 章'), findsOneWidget);

    // 再平滑向上滚动即可自然回到第 1 章
    for (var i = 0; i < 10; i++) {
      if (find.textContaining('滚动 · 第 1/3 章').evaluate().isNotEmpty) break;
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 450));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('滚动 · 第 1/3 章'), findsOneWidget);
  });

  testWidgets('滑动翻页后进度落盘，重开回到同一页', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    final afterDrag = footerText(tester);
    expect(pageNumber(tester), 2);

    final saved = await db.select(db.readingProgressEntries).getSingleOrNull();
    expect(saved, isNotNull);
    expect(saved!.anchorText, isNotNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();
    expect(footerText(tester), afterDrag);
  });

  testWidgets('目录跳转：选第 3 章 → 标题与页码同步', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('目录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('第3章 测试章节3').last);
    await tester.pumpAndSettle();

    expect(footerText(tester), contains('第 3/3 章'));
  });

  testWidgets('改字号：页数增加，重排后位置不跳回开头（严格漂移断言）', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();

    final pagesBefore = totalPages(tester);
    final savedBefore =
        await db.select(db.readingProgressEntries).getSingle();
    final firstPageChars = savedBefore.charOffset;
    expect(firstPageChars, greaterThan(0));

    await tester.tap(find.byTooltip('字体'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('增大字号'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('增大字号'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    final pagesAfter = totalPages(tester);
    expect(pagesAfter, greaterThan(pagesBefore));

    final savedAfter =
        await db.select(db.readingProgressEntries).getSingle();
    expect(savedAfter.charOffset, greaterThan(0), reason: '改字号不应跳回开头');
    final driftChars = (savedAfter.charOffset - savedBefore.charOffset).abs();
    expect(driftChars, lessThan(firstPageChars),
        reason: '重排偏差应小于 1 屏（$firstPageChars 字）');
  });

  testWidgets('上下滚动模式正常退出（dispose）不能把进度归零（P0 回归）', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('上下滚动'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.textContaining('滚动 · 第'), findsOneWidget);

    // 向下大幅滚动，使进度显著大于 0
    final scrollable = tester.widget<CustomScrollView>(
      find.byType(CustomScrollView),
    );
    final controller = scrollable.controller!;
    expect(controller.position.maxScrollExtent, greaterThan(200));
    controller.jumpTo(400);
    await tester.pumpAndSettle();

    // 触发 dispose（模拟用户点击返回键正常退出）
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    final saved = await db.select(db.readingProgressEntries).getSingle();
    expect(saved.charOffset, greaterThan(100),
        reason: 'dispose 必须在销毁 ScrollController 前保存快照，不能覆写为 0');
  });

  testWidgets('上下滚动模式下点击屏幕呼出与收起菜单后保持滚动位置不回开头', (tester) async {
    await db.into(db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: ReaderSettings.keyMode,
            value: ReaderMode.scroll.name,
          ),
        );

    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();

    final scrollable = find.byType(CustomScrollView);
    expect(scrollable, findsOneWidget);

    // 向下滚动一段距离
    await tester.drag(scrollable, const Offset(0, -600));
    await tester.pumpAndSettle();
    final beforeTap =
        tester.widget<CustomScrollView>(scrollable).controller!.offset;
    expect(beforeTap, greaterThan(200));

    // 点击屏幕中央呼出菜单栏：滚动位置不应被重置为 0
    final center = tester.getCenter(find.byType(Scaffold));
    await tester.tapAt(center);
    await tester.pumpAndSettle();
    final afterShow =
        tester.widget<CustomScrollView>(scrollable).controller!.offset;
    expect(afterShow, closeTo(beforeTap, 20));

    // 再点屏幕中央收起菜单栏：滚动位置依然保持
    await tester.tapAt(center);
    await tester.pumpAndSettle();
    final afterHide =
        tester.widget<CustomScrollView>(scrollable).controller!.offset;
    expect(afterHide, closeTo(beforeTap, 20));
  });

  testWidgets('双锚点恢复：chapterIdx 偏移时按 anchorChapterTitle 定位回正确章节',
      (tester) async {
    await db.into(db.readingProgressEntries).insertOnConflictUpdate(
          ReadingProgressEntriesCompanion.insert(
            bookId: drift.Value(book.id),
            chapterIdx: 0, // 假设分章变动导致旧索引指向第 1 章
            charOffset: 0,
            anchorChapterTitle: const drift.Value('第3章 测试章节3'),
            updatedAt: DateTime.now(),
          ),
        );

    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();
    expect(footerText(tester), contains('第 3/3 章'));
  });

  testWidgets('设置面板可手动切换编码并持久化到数据库（F3）', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BIG5 (繁体)'));
    await tester.pumpAndSettle();

    final updated = await (db.select(db.books)
          ..where((t) => t.id.equals(book.id)))
        .getSingle();
    expect(updated.encoding, 'big5');
  });

  testWidgets('字号设置持久化：写入 Settings 表且重开后保持更大页数', (tester) async {
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();
    final initialPages = totalPages(tester);

    await tester.tap(find.byTooltip('字体'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('增大字号'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('增大字号'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    final enlargedPages = totalPages(tester);
    expect(enlargedPages, greaterThan(initialPages));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(buildReader());
    await tester.pumpAndSettle();
    expect(totalPages(tester), enlargedPages, reason: '重开后应恢复已持久化的字号与页数');
  });

  test('loadBookText：真实文件解码 + 清洗后可读（走真实 IO 与 isolate）', () async {
    final dir = await Directory.systemTemp.createTemp('loader_test');
    try {
      final file = File('${dir.path}${Platform.pathSeparator}b.txt')
        ..writeAsBytesSync(bytes);
      final real = Book(
        id: 99,
        title: '真实加载',
        filePath: file.path,
        fileHash: 'h',
        fileSize: bytes.length,
        format: 'txt',
        encoding: 'utf-8',
        wordCount: 0,
        chapterCount: 0,
        addedAt: DateTime.now(),
        indexVersion: 1,
        tagReviewPending: false,
      );
      final text = await loadBookText(real);
      expect(text, contains('第1章 测试章节1'));
      expect(text, contains('第3章 测试章节3'));
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
