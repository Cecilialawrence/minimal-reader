import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/data/database.dart';
import 'package:minimal_reader/core/data/tag_service.dart';

void main() {
  late AppDatabase db;
  late int bookId;

  setUp(() async {
    db = AppDatabase.memory();
    bookId = await db.into(db.books).insert(BooksCompanion.insert(
          title: '测试书',
          filePath: '/t.txt',
          fileHash: 'h',
          fileSize: 1,
          format: 'txt',
          encoding: 'utf-8',
          addedAt: DateTime.now(),
        ));
  });

  tearDown(() => db.close());

  test('新建标签：同名同层幂等', () async {
    final a = await TagService.createTag(db, '升级流');
    final b = await TagService.createTag(db, '升级流');
    expect(a.id, b.id);
    expect(await TagService.allTags(db), hasLength(1));
  });

  test('标签名前后空白被裁掉，空名抛错', () async {
    final tag = await TagService.createTag(db, '  无女主  ');
    expect(tag.name, '无女主');
    expect(() => TagService.createTag(db, '   '), throwsArgumentError);
  });

  test('打标与取消都幂等', () async {
    final tag = await TagService.createTag(db, '升级流');

    await TagService.setTag(db, bookId: bookId, tagId: tag.id, on: true);
    await TagService.setTag(db, bookId: bookId, tagId: tag.id, on: true);
    expect(await TagService.tagIdsOf(db, bookId), {tag.id});

    await TagService.setTag(db, bookId: bookId, tagId: tag.id, on: false);
    await TagService.setTag(db, bookId: bookId, tagId: tag.id, on: false);
    expect(await TagService.tagIdsOf(db, bookId), isEmpty);
  });

  test('tagNamesByBook 合并正式标签与自由标签', () async {
    final tag = await TagService.createTag(db, '升级流');
    await TagService.setTag(db, bookId: bookId, tagId: tag.id, on: true);
    await db.into(db.freeTags).insert(
          FreeTagsCompanion.insert(bookId: bookId, name: '自定义'),
        );

    final map = await TagService.tagNamesByBook(db);
    expect(map[bookId], containsAll(['升级流', '自定义']));
  });

  test('打标带 manual 来源与置信度 1.0', () async {
    final tag = await TagService.createTag(db, '升级流');
    await TagService.setTag(db, bookId: bookId, tagId: tag.id, on: true);
    final row = await db.select(db.bookTags).getSingle();
    expect(row.source, 'manual');
    expect(row.confidence, 1.0);
  });
}