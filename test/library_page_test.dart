import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minimal_reader/app/providers.dart';
import 'package:minimal_reader/core/data/database.dart';
import 'package:minimal_reader/core/data/tag_service.dart';
import 'package:minimal_reader/features/library/library_page.dart';
import 'package:minimal_reader/features/reader/reader_page.dart';

void main() {
  late AppDatabase db;

  Future<int> addBook(String title, {DateTime? lastReadAt}) =>
      db.into(db.books).insert(
            BooksCompanion.insert(
              title: title,
              filePath: '/$title.txt',
              fileHash: 'h$title',
              fileSize: 1,
              format: 'txt',
              encoding: 'utf-8',
              author: drift.Value('作者$title'),
              chapterCount: const drift.Value(3),
              wordCount: const drift.Value(1000),
              addedAt: DateTime.now(),
              lastReadAt: drift.Value(lastReadAt),
            ),
          );

  Widget wrapLibrary({BookTextLoader? readerTextLoader}) => ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          home: LibraryPage(readerTextLoader: readerTextLoader),
        ),
      );

  setUp(() => db = AppDatabase.memory());
  tearDown(() => db.close());

  testWidgets('长按书打开打标面板，点标签写入数据库', (tester) async {
    await addBook('测试书');
    await TagService.createTag(db, '升级流', layer: 'structure');

    await tester.pumpWidget(wrapLibrary());
    await tester.pumpAndSettle();
    expect(find.text('测试书'), findsOneWidget);

    await tester.longPress(find.text('测试书'));
    await tester.pumpAndSettle();
    expect(find.textContaining('给《测试书》打标'), findsOneWidget);

    await tester.tap(find.text('升级流'));
    await tester.pumpAndSettle();

    final rows = await db.select(db.bookTags).get();
    expect(rows, hasLength(1));
    expect(rows.single.source, 'manual');

    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    expect(find.text('升级流'), findsOneWidget);
  });

  testWidgets('打标面板可新建标签并自动打上（默认英文层 genre）', (tester) async {
    await addBook('测试书');
    await tester.pumpWidget(wrapLibrary());
    await tester.pumpAndSettle();

    await tester.longPress(find.text('测试书'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '蒸汽朋克');
    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();

    final tags = await db.select(db.tags).get();
    final created = tags.singleWhere((t) => t.name == '蒸汽朋克');
    expect(created.layer, 'genre');
    expect(await db.select(db.bookTags).get(), hasLength(1));
  });

  testWidgets('筛选：包含标签后只显示匹配的书', (tester) async {
    final aId = await addBook('书甲');
    await addBook('书乙');
    final tag = await TagService.createTag(db, '升级流', layer: 'structure');
    await TagService.setTag(db, bookId: aId, tagId: tag.id, on: true);

    await tester.pumpWidget(wrapLibrary());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ActionChip, '筛选'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('包含'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('应用'));
    await tester.pumpAndSettle();

    expect(find.text('书甲'), findsOneWidget);
    expect(find.text('书乙'), findsNothing);
    expect(find.textContaining('包含·升级流'), findsOneWidget);
  });

  testWidgets('筛选：排除标签后隐藏命中的书', (tester) async {
    final aId = await addBook('书甲');
    await addBook('书乙');
    final tag = await TagService.createTag(db, '系统流', layer: 'structure');
    await TagService.setTag(db, bookId: aId, tagId: tag.id, on: true);

    await tester.pumpWidget(wrapLibrary());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ActionChip, '筛选'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('排除'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('应用'));
    await tester.pumpAndSettle();

    expect(find.text('书甲'), findsNothing);
    expect(find.text('书乙'), findsOneWidget);
  });

  testWidgets('筛选：仅看未归类只显示无标签的书（F12）', (tester) async {
    final aId = await addBook('已打标书');
    await addBook('未归类书');
    final tag = await TagService.createTag(db, '升级流', layer: 'structure');
    await TagService.setTag(db, bookId: aId, tagId: tag.id, on: true);

    await tester.pumpWidget(wrapLibrary());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ActionChip, '筛选'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('仅看未归类'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('应用'));
    await tester.pumpAndSettle();

    expect(find.text('未归类书'), findsOneWidget);
    expect(find.text('已打标书'), findsNothing);
    expect(find.text('未归类'), findsOneWidget);
  });

  testWidgets('筛选无结果时给出清除入口', (tester) async {
    await addBook('书甲');
    await TagService.createTag(db, '升级流', layer: 'structure');

    await tester.pumpWidget(wrapLibrary());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ActionChip, '筛选'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('包含'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('应用'));
    await tester.pumpAndSettle();

    expect(find.text('没有符合筛选的书'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '清除筛选'));
    await tester.pumpAndSettle();
    expect(find.text('书甲'), findsOneWidget);
  });

  testWidgets('随机挑一本：从当前结果打开阅读页', (tester) async {
    await addBook('书甲');
    await addBook('书乙');

    await tester.pumpWidget(wrapLibrary(readerTextLoader: (_) async => ''));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('随机挑一本'));
    await tester.pumpAndSettle();
    expect(find.byType(ReaderPage), findsOneWidget);
  });

  testWidgets('空书库时随机按钮不可用', (tester) async {
    await tester.pumpWidget(wrapLibrary());
    await tester.pumpAndSettle();
    final button = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.casino_outlined),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('顶部显示最近阅读「继续阅读」卡片', (tester) async {
    await addBook('最近看的书', lastReadAt: DateTime(2026, 12, 16));
    await tester.pumpWidget(wrapLibrary());
    await tester.pumpAndSettle();
    expect(find.text('继续阅读 · 最近看的书'), findsOneWidget);
  });
}
