import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minimal_reader/app/providers.dart';
import 'package:minimal_reader/core/data/book_service.dart';
import 'package:minimal_reader/core/data/database.dart';
import 'package:minimal_reader/core/data/tag_service.dart';
import 'package:minimal_reader/features/library/library_page.dart';

void main() {
  late AppDatabase db;

  Future<int> addBook(String title, {String author = '作者'}) =>
      db.into(db.books).insert(
            BooksCompanion.insert(
              title: title,
              filePath: '/$title.txt',
              fileHash: 'h$title',
              fileSize: 1,
              format: 'txt',
              encoding: 'utf-8',
              author: Value(author),
              chapterCount: const Value(1),
              wordCount: const Value(100),
              addedAt: DateTime.now(),
            ),
          );

  Widget wrapLibrary() => ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: LibraryPage()),
      );

  setUp(() => db = AppDatabase.memory());
  tearDown(() => db.close());

  test('移出书库级联删除章节/标签/进度/自由标签/去重链接', () async {
    final bookId = await addBook('测试书');
    final dupId = await db.into(db.books).insert(
          BooksCompanion.insert(
            title: '重复副本',
            filePath: '/dup.txt',
            fileHash: 'h测试书',
            fileSize: 1,
            format: 'txt',
            encoding: 'utf-8',
            canonicalId: Value(bookId),
            addedAt: DateTime.now(),
          ),
        );
    await db.into(db.duplicateLinks).insert(DuplicateLinksCompanion.insert(
          bookId: dupId,
          canonicalId: bookId,
          matchType: 'hash',
          similarity: 1.0,
          confirmed: 1,
        ));
    await db.into(db.chapters).insert(ChaptersCompanion.insert(
          bookId: bookId,
          idx: 0,
          title: '第一章',
          byteStart: 0,
          byteEnd: 10,
        ));
    final tag = await TagService.createTag(db, '升级流', layer: 'structure');
    await TagService.setTag(db, bookId: bookId, tagId: tag.id, on: true);
    await db.into(db.freeTags).insert(
          FreeTagsCompanion.insert(bookId: bookId, name: '自定义'),
        );
    await db.into(db.readingProgressEntries).insert(
          ReadingProgressEntriesCompanion.insert(
            bookId: Value(bookId),
            chapterIdx: 0,
            charOffset: 5,
            updatedAt: DateTime.now(),
          ),
        );

    await BookService.removeFromLibrary(db, bookId);

    expect(await db.select(db.books).get(), isEmpty);
    expect(await db.select(db.chapters).get(), isEmpty);
    expect(await db.select(db.bookTags).get(), isEmpty);
    expect(await db.select(db.freeTags).get(), isEmpty);
    expect(await db.select(db.readingProgressEntries).get(), isEmpty);
    expect(await db.select(db.duplicateLinks).get(), isEmpty);
    expect(await db.select(db.tags).get(), hasLength(1));
  });

  test('filterByQuery 按书名与作者过滤，不区分英文大小写', () {
    final books = [
      Book(
        id: 1,
        title: '斗破面具人',
        filePath: '',
        fileHash: '',
        fileSize: 0,
        format: 'txt',
        encoding: 'utf-8',
        wordCount: 0,
        chapterCount: 0,
        addedAt: DateTime.now(),
        indexVersion: 2,
        tagReviewPending: false,
        author: 'BigWolf',
      ),
      Book(
        id: 2,
        title: 'Harry Potter 同人',
        filePath: '',
        fileHash: '',
        fileSize: 0,
        format: 'txt',
        encoding: 'utf-8',
        wordCount: 0,
        chapterCount: 0,
        addedAt: DateTime.now(),
        indexVersion: 2,
        tagReviewPending: false,
      ),
    ];
    expect(BookService.filterByQuery(books, '斗破').map((b) => b.id), [1]);
    expect(BookService.filterByQuery(books, 'bigwolf').map((b) => b.id), [1]);
    expect(BookService.filterByQuery(books, 'HARRY').map((b) => b.id), [2]);
    expect(BookService.filterByQuery(books, ''), hasLength(2));
    expect(BookService.filterByQuery(books, '不存在'), isEmpty);
  });

  testWidgets('搜索：按书名过滤列表（走数据库防抖查询）', (tester) async {
    await addBook('书甲');
    await addBook('书乙');

    await tester.pumpWidget(wrapLibrary());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('搜索'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '甲');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.text('书甲'), findsOneWidget);
    expect(find.text('书乙'), findsNothing);
  });

  testWidgets('移出书库：二次确认后列表移除记录', (tester) async {
    await addBook('测试书');

    await tester.pumpWidget(wrapLibrary());
    await tester.pumpAndSettle();

    await tester.longPress(find.text('测试书'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('移出书库'));
    await tester.pumpAndSettle();
    expect(find.textContaining('不会删除源文件'), findsOneWidget);

    await tester.tap(find.text('移出'));
    await tester.pumpAndSettle();

    expect(find.text('测试书'), findsNothing);
    expect(await db.select(db.books).get(), isEmpty);
  });
}
