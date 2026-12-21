import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/data/book_filter.dart';
import 'package:minimal_reader/core/data/database.dart';

void main() {
  late AppDatabase db;
  late int aId, bId, cId, dId, eId;

  Future<int> addBook(
    String title, {
    String? author,
    int? canonicalId,
  }) =>
      db.into(db.books).insert(BooksCompanion.insert(
        title: title,
        author: Value(author),
        filePath: '/$title.txt',
        fileHash: 'h$title',
        fileSize: 1,
        format: 'txt',
        encoding: 'utf-8',
        canonicalId: Value(canonicalId),
        addedAt: DateTime.now(),
      ));

  Future<int> addTag(String name, String layer) =>
      db.into(db.tags).insert(TagsCompanion.insert(
            name: name,
            layer: layer,
            vocabVersion: '1.4',
          ));

  Future<void> tagBook(int bookId, int tagId) =>
      db.into(db.bookTags).insert(BookTagsCompanion.insert(
            bookId: bookId,
            tagId: tagId,
            source: 'manual',
            confidence: 1.0,
            createdAt: DateTime.now(),
          ));

  setUp(() async {
    db = AppDatabase.memory();
    aId = await addBook('A', author: 'Alpha');
    bId = await addBook('B', author: 'Beta');
    cId = await addBook('C', author: 'Gamma');
    dId = await addBook('D');
    eId = await addBook('E 升级且系统');
    // 去重副记录不应出现在默认书库查询中
    await addBook('A 副本', canonicalId: aId);

    final upgrade = await addTag('升级流', 'structure');
    final system = await addTag('系统流', 'structure');
    final noHeroine = await addTag('无女主', 'romance');

    await tagBook(aId, upgrade);
    await tagBook(aId, noHeroine);
    await tagBook(bId, upgrade);
    await tagBook(cId, system);
    await tagBook(eId, upgrade);
    await tagBook(eId, system);
  });

  tearDown(() => db.close());

  Future<List<int>> ids(BookFilter filter, {String query = ''}) async =>
      (await BookQueries.books(db, filter: filter, query: query))
          .map((b) => b.id)
          .toList();

  List<int> sorted(List<int> values) => values..sort();

  test('无筛选返回全部主记录（不含重复副本）', () async {
    expect(
      sorted(await ids(const BookFilter())),
      sorted([aId, bId, cId, dId, eId]),
    );
  });

  test('包含单个标签', () async {
    final tags = await db.select(db.tags).get();
    final upgrade = tags.firstWhere((t) => t.name == '升级流').id;
    expect(
      sorted(await ids(BookFilter(includeTagIds: {upgrade}))),
      sorted([aId, bId, eId]),
    );
  });

  test('包含多选是 AND：必须同时具备', () async {
    final tags = await db.select(db.tags).get();
    final upgrade = tags.firstWhere((t) => t.name == '升级流').id;
    final noHeroine = tags.firstWhere((t) => t.name == '无女主').id;
    expect(await ids(BookFilter(includeTagIds: {upgrade, noHeroine})), [aId]);
  });

  test('排除多选是 OR：命中任一即排除', () async {
    final tags = await db.select(db.tags).get();
    final system = tags.firstWhere((t) => t.name == '系统流').id;
    final upgrade = tags.firstWhere((t) => t.name == '升级流').id;
    expect(
      sorted(await ids(BookFilter(excludeTagIds: {system, upgrade}))),
      sorted([dId]),
    );
  });

  test('PRD 场景：包含升级流、排除系统流（同时具备两者的 E 必须被排除）', () async {
    final tags = await db.select(db.tags).get();
    final upgrade = tags.firstWhere((t) => t.name == '升级流').id;
    final system = tags.firstWhere((t) => t.name == '系统流').id;
    expect(
      sorted(await ids(BookFilter(
        includeTagIds: {upgrade},
        excludeTagIds: {system},
      ))),
      sorted([aId, bId]),
    );
  });

  test('仅看未归类只返回无任何标签的书', () async {
    expect(await ids(const BookFilter(onlyUncategorized: true)), [dId]);
  });

  test('未知标签 id 不影响结果', () async {
    expect(await ids(const BookFilter(includeTagIds: {999})), isEmpty);
    expect(
      sorted(await ids(const BookFilter(excludeTagIds: {999}))),
      sorted([aId, bId, cId, dId, eId]),
    );
  });

  test('toggleInclude / toggleExclude 与 onlyUncategorized 自动互斥', () {
    const empty = BookFilter();
    final inc = empty.toggleInclude(1);
    expect(inc.includeTagIds, {1});
    final exc = inc.toggleExclude(1);
    expect(exc.includeTagIds, isEmpty);
    expect(exc.excludeTagIds, {1});
    final back = exc.toggleInclude(1);
    expect(back.excludeTagIds, isEmpty);
    expect(back.includeTagIds, {1});
    final uncat = back.toggleUncategorized();
    expect(uncat.onlyUncategorized, isTrue);
    expect(uncat.includeTagIds, isEmpty);
    expect(uncat.toggleInclude(2).onlyUncategorized, isFalse);
  });

  test('数据库级搜索支持分页且不区分大小写，突破首屏截断', () async {
    for (var i = 0; i < 120; i++) {
      await addBook('普通书_$i');
    }
    final targetId = await addBook('RareNeedle_999', author: 'SpecialAuthor');

    // 第一页 limit=10 不含全部，但 query 搜索必须能跨页命中
    final foundByTitle = await ids(const BookFilter(), query: 'rareneedle');
    expect(foundByTitle, [targetId]);
    final foundByAuthor = await ids(const BookFilter(), query: 'alpha');
    expect(foundByAuthor, [aId]);
  });

  test('tagNamesOf 合并正式标签与自由标签并去重', () async {
    await db.into(db.freeTags).insert(FreeTagsCompanion.insert(
          bookId: aId,
          name: '自定义',
        ));
    final names = await BookQueries.tagNamesOf(db, aId);
    expect(names, containsAll(['升级流', '无女主', '自定义']));
  });

  test('onlyPendingReview 筛选、与未归类互斥，以及自由标签搜索', () async {
    await (db.update(db.books)..where((b) => b.id.equals(bId)))
        .write(const BooksCompanion(tagReviewPending: Value(true)));
    expect(await ids(const BookFilter(onlyPendingReview: true)), [bId]);
    expect(
      await BookQueries.matchingIds(
        db,
        filter: const BookFilter(onlyPendingReview: true),
      ),
      [bId],
    );
    expect(await BookQueries.pendingReviewCount(db), 1);

    final toggled = const BookFilter(onlyUncategorized: true).togglePendingReview();
    expect(toggled.onlyPendingReview, isTrue);
    expect(toggled.onlyUncategorized, isFalse);

    // 自由标签可被搜索命中（但不进入受控筛选）
    await db.into(db.freeTags).insert(FreeTagsCompanion.insert(
          bookId: cId,
          name: '独特IP标记',
        ));
    expect(await ids(const BookFilter(), query: '独特ip'), [cId]);
  });
}
