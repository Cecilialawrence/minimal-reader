import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/data/database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.memory());
  tearDown(() => db.close());

  Future<int> addBook(String title, {String hash = 'h1'}) {
    return db.into(db.books).insert(BooksCompanion.insert(
          title: title,
          filePath: '/books/$title.txt',
          fileHash: hash,
          fileSize: 1024,
          format: 'txt',
          encoding: 'utf-8',
          addedAt: DateTime(2026, 1, 1),
        ));
  }

  group('书库基础', () {
    test('插入书籍并可读回', () async {
      final id = await addBook('测试书');
      final rows = await db.select(db.books).get();
      expect(rows.length, 1);
      expect(rows.first.id, id);
      expect(rows.first.title, '测试书');
      expect(rows.first.chapterCount, 0, reason: '默认值应为 0');
    });

    test('章节与书籍级联删除', () async {
      final id = await addBook('待删书');
      await db.into(db.chapters).insert(ChaptersCompanion.insert(
            bookId: id,
            idx: 0,
            title: '第一章',
            byteStart: 0,
            byteEnd: 100,
          ));
      expect((await db.select(db.chapters).get()).length, 1);

      await (db.delete(db.books)..where((t) => t.id.equals(id))).go();
      expect((await db.select(db.chapters).get()), isEmpty,
          reason: '开启外键后，删书应级联删除章节');
    });
  });

  group('标签与筛选', () {
    Future<int> addTag(String name, String layer) {
      return db.into(db.tags).insert(TagsCompanion.insert(
            name: name,
            layer: layer,
            vocabVersion: '1.4',
          ));
    }

    Future<void> bind(int bookId, int tagId, {String source = 'llm'}) {
      return db.into(db.bookTags).insert(BookTagsCompanion.insert(
            bookId: bookId,
            tagId: tagId,
            source: source,
            confidence: 0.9,
            createdAt: DateTime(2026, 1, 1),
          ));
    }

    test('包含 + 排除组合筛选', () async {
      final tUp = await addTag('升级流', 'structure');
      final tSys = await addTag('系统流', 'structure');

      final a = await addBook('A 纯升级');
      final b = await addBook('B 升级+系统');
      await bind(a, tUp);
      await bind(b, tUp);
      await bind(b, tSys);

      // 只要「升级流」且不含「系统流」
      final query = db.select(db.books).join([
        innerJoin(db.bookTags, db.bookTags.bookId.equalsExp(db.books.id)),
      ])
        ..where(db.bookTags.tagId.equals(tUp))
        ..where(db.books.id.isNotInQuery(
          db.selectOnly(db.bookTags)
            ..addColumns([db.bookTags.bookId])
            ..where(db.bookTags.tagId.equals(tSys)),
        ));

      final rows = await query.get();
      expect(rows.length, 1);
      expect(rows.first.readTable(db.books).title, 'A 纯升级');
    });

    test('手动来源优先级可查询', () async {
      final t = await addTag('仙侠修仙', 'genre');
      final b = await addBook('书');
      await bind(b, t, source: 'llm');
      final manual = await db.into(db.bookTags).insert(
            BookTagsCompanion.insert(
              bookId: b,
              tagId: t,
              source: 'manual',
              confidence: 1.0,
              createdAt: DateTime(2026, 1, 2),
            ),
            mode: InsertMode.insertOrReplace,
          );
      expect(manual, greaterThan(0));
      final rows = await db.select(db.bookTags).get();
      expect(rows.first.source, 'manual', reason: '插回同一条应覆盖为 manual');
    });
  });

  group('阅读进度', () {
    test('双锚点存取，重复保存不产生多行', () async {
      final id = await addBook('进度书');
      final companion = ReadingProgressEntriesCompanion.insert(
        bookId: Value(id),
        chapterIdx: 3,
        charOffset: 1200,
        anchorChapterTitle: const Value('第三章 风起'),
        anchorText: const Value('他抬起头看向远方'),
        updatedAt: DateTime(2026, 1, 1),
      );
      await db.into(db.readingProgressEntries).insertOnConflictUpdate(companion);
      await db.into(db.readingProgressEntries).insertOnConflictUpdate(
            companion.copyWith(
              chapterIdx: const Value(4),
              charOffset: const Value(50),
              updatedAt: Value(DateTime(2026, 1, 2)),
            ),
          );

      final rows = await db.select(db.readingProgressEntries).get();
      expect(rows.length, 1, reason: '一本书只应有一条进度');
      expect(rows.first.chapterIdx, 4);
      expect(rows.first.anchorChapterTitle, '第三章 风起');
    });
  });

  group('打标队列', () {
    test('可按状态取出待处理任务', () async {
      final id = await addBook('队列书');
      await db.into(db.tagJobs).insert(TagJobsCompanion.insert(
            bookId: id,
            status: 'pending',
            createdAt: DateTime(2026, 1, 1),
          ));
      await db.into(db.tagJobs).insert(TagJobsCompanion.insert(
            bookId: id,
            status: 'done',
            createdAt: DateTime(2026, 1, 2),
          ));

      final pending = await (db.select(db.tagJobs)
            ..where((t) => t.status.equals('pending')))
          .get();
      expect(pending.length, 1);
    });
  });

  group('schema v2 → v4 与 v3 → v4 迁移', () {
    test('v2 跨版本升级至 v4：合并旧版中文 layer、保留关联并补齐 v4 列与索引', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      // 构造真实 schema v2 内存库与数据
      final raw = NativeDatabase.memory(
        setup: (sqliteDb) {
            sqliteDb.execute('PRAGMA user_version = 2');
            sqliteDb.execute('''
              CREATE TABLE books (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                title TEXT NOT NULL,
                author TEXT NULL,
                file_path TEXT NOT NULL,
                file_uri TEXT NULL,
                file_hash TEXT NOT NULL,
                file_size INTEGER NOT NULL,
                format TEXT NOT NULL,
                encoding TEXT NOT NULL,
                word_count INTEGER NOT NULL DEFAULT 0,
                chapter_count INTEGER NOT NULL DEFAULT 0,
                canonical_id INTEGER NULL,
                added_at INTEGER NOT NULL,
                last_read_at INTEGER NULL,
                source_modified INTEGER NULL
              );
              CREATE TABLE chapters (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
                idx INTEGER NOT NULL,
                title TEXT NOT NULL,
                char_start INTEGER NOT NULL DEFAULT 0,
                char_end INTEGER NOT NULL DEFAULT 0,
                byte_start INTEGER NOT NULL,
                byte_end INTEGER NOT NULL,
                UNIQUE(book_id, idx)
              );
              CREATE TABLE tags (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                layer TEXT NOT NULL,
                deprecated INTEGER NOT NULL DEFAULT 0,
                vocab_version TEXT NOT NULL,
                UNIQUE(name, layer)
              );
              CREATE TABLE book_tags (
                book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
                tag_id INTEGER NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
                source TEXT NOT NULL,
                confidence REAL NOT NULL,
                created_at INTEGER NOT NULL,
                PRIMARY KEY(book_id, tag_id)
              );
              CREATE TABLE free_tags (
                book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
                name TEXT NOT NULL,
                PRIMARY KEY(book_id, name)
              );
              CREATE TABLE reading_progress_entries (
                book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
                chapter_idx INTEGER NOT NULL,
                char_offset INTEGER NOT NULL,
                anchor_chapter_title TEXT NULL,
                anchor_text TEXT NULL,
                updated_at INTEGER NOT NULL,
                PRIMARY KEY(book_id)
              );
              CREATE TABLE duplicate_links (
                book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
                canonical_id INTEGER NOT NULL,
                match_type TEXT NOT NULL,
                similarity REAL NOT NULL,
                confirmed INTEGER NOT NULL,
                PRIMARY KEY(book_id, canonical_id)
              );
              CREATE TABLE tag_jobs (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
                status TEXT NOT NULL,
                attempts INTEGER NOT NULL DEFAULT 0,
                last_error TEXT NULL,
                created_at INTEGER NOT NULL
              );
              CREATE TABLE book_images (
                book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
                src TEXT NOT NULL,
                file_path TEXT NOT NULL,
                width INTEGER NOT NULL,
                height INTEGER NOT NULL,
                PRIMARY KEY(book_id, src)
              );
              CREATE TABLE settings (
                key TEXT NOT NULL PRIMARY KEY,
                value TEXT NOT NULL
              );
            ''');
            sqliteDb.execute(
              "INSERT INTO books (id, title, file_path, file_hash, file_size, format, encoding, added_at) "
              "VALUES (1, '旧书', '/old.txt', 'h1', 10, 'txt', 'utf-8', 1000);",
            );
            // 同名冲突：('升级流', '题材') 与 ('升级流', 'structure') 同时存在
            sqliteDb.execute(
              "INSERT INTO tags (id, name, layer, vocab_version) VALUES "
              "(1, '升级流', '题材', 'seed-v1'), "
              "(2, '升级流', 'structure', '1.4'), "
              "(3, '无女主', '题材', 'seed-v1'), "
              "(4, '自定义题材', '题材', 'manual');",
            );
            sqliteDb.execute(
              "INSERT INTO book_tags (book_id, tag_id, source, confidence, created_at) "
              "VALUES (1, 1, 'manual', 1.0, 1000);",
            );
            // 孤儿去重链接（canonical_id=999 不存在）
            sqliteDb.execute(
              "INSERT INTO duplicate_links (book_id, canonical_id, match_type, similarity, confirmed) "
              "VALUES (1, 999, 'hash', 1.0, 1);",
            );
          },
        );
        final migrated = AppDatabase(raw);
        final books = await migrated.select(migrated.books).get();
        expect(books.single.indexVersion, 1, reason: '旧书默认保留 indexVersion=1');

        final tags = await migrated.select(migrated.tags).get();
        expect(tags.where((t) => t.name == '升级流'), hasLength(1));
        expect(tags.singleWhere((t) => t.name == '升级流').layer, 'structure');
        expect(tags.singleWhere((t) => t.name == '无女主').layer, 'romance');
        expect(tags.singleWhere((t) => t.name == '自定义题材').layer, 'genre');

        final bt = await migrated.select(migrated.bookTags).get();
        expect(bt.single.tagId, 2, reason: 'book_tags 应合并到已存在的英文层级标签 id=2');

        expect(await migrated.select(migrated.duplicateLinks).get(), isEmpty,
            reason: '孤儿去重链接应在迁移时清理');

        final idxRows = await migrated
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type='index' AND name LIKE 'idx_%'",
            )
            .get();
        final idxNames = idxRows.map((r) => r.read<String>('name')).toSet();
        expect(
          idxNames,
          containsAll([
            'idx_books_canonical_id',
            'idx_books_file_hash',
            'idx_book_tags_tag_id',
            'idx_tag_jobs_status',
            'idx_books_tag_review_pending',
          ]),
        );
        expect(books.single.tagReviewPending, isFalse);
        expect(books.single.tagConfidence, isNull);
        expect(books.single.tagReason, isNull);

        await migrated.close();
    });

    test('v3 升级至 v4：新增打标元数据列与 idx_books_tag_review_pending 索引', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final raw = NativeDatabase.memory(
        setup: (sqliteDb) {
          sqliteDb.execute('PRAGMA user_version = 3');
          sqliteDb.execute('''
            CREATE TABLE books (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              author TEXT NULL,
              file_path TEXT NOT NULL,
              file_uri TEXT NULL,
              file_hash TEXT NOT NULL,
              content_hash TEXT NULL,
              file_size INTEGER NOT NULL,
              format TEXT NOT NULL,
              encoding TEXT NOT NULL,
              word_count INTEGER NOT NULL DEFAULT 0,
              chapter_count INTEGER NOT NULL DEFAULT 0,
              canonical_id INTEGER NULL,
              added_at INTEGER NOT NULL,
              last_read_at INTEGER NULL,
              source_modified INTEGER NULL,
              index_version INTEGER NOT NULL DEFAULT 1
            );
            CREATE TABLE chapters (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
              idx INTEGER NOT NULL,
              title TEXT NOT NULL,
              char_start INTEGER NOT NULL DEFAULT 0,
              char_end INTEGER NOT NULL DEFAULT 0,
              byte_start INTEGER NOT NULL,
              byte_end INTEGER NOT NULL,
              UNIQUE(book_id, idx)
            );
            CREATE TABLE tags (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              layer TEXT NOT NULL,
              deprecated INTEGER NOT NULL DEFAULT 0,
              vocab_version TEXT NOT NULL,
              UNIQUE(name, layer)
            );
            CREATE TABLE book_tags (
              book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
              tag_id INTEGER NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
              source TEXT NOT NULL,
              confidence REAL NOT NULL,
              created_at INTEGER NOT NULL,
              PRIMARY KEY(book_id, tag_id)
            );
            CREATE TABLE free_tags (
              book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
              name TEXT NOT NULL,
              PRIMARY KEY(book_id, name)
            );
            CREATE TABLE reading_progress_entries (
              book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
              chapter_idx INTEGER NOT NULL,
              char_offset INTEGER NOT NULL,
              anchor_chapter_title TEXT NULL,
              anchor_text TEXT NULL,
              updated_at INTEGER NOT NULL,
              PRIMARY KEY(book_id)
            );
            CREATE TABLE duplicate_links (
              book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
              canonical_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
              match_type TEXT NOT NULL,
              similarity REAL NOT NULL,
              confirmed INTEGER NOT NULL,
              PRIMARY KEY(book_id, canonical_id)
            );
            CREATE TABLE tag_jobs (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
              status TEXT NOT NULL,
              attempts INTEGER NOT NULL DEFAULT 0,
              last_error TEXT NULL,
              created_at INTEGER NOT NULL
            );
            CREATE TABLE book_images (
              book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
              src TEXT NOT NULL,
              file_path TEXT NOT NULL,
              width INTEGER NOT NULL,
              height INTEGER NOT NULL,
              PRIMARY KEY(book_id, src)
            );
            CREATE TABLE settings (
              key TEXT NOT NULL PRIMARY KEY,
              value TEXT NOT NULL
            );
            INSERT INTO books (id, title, file_path, file_hash, file_size, format, encoding, added_at, index_version)
            VALUES (1, 'v3书', '/v3.txt', 'hv3', 100, 'txt', 'utf-8', 2000, 2);
          ''');
        },
      );
      final migrated = AppDatabase(raw);
      final book = (await migrated.select(migrated.books).get()).single;
      expect(book.indexVersion, 2);
      expect(book.tagReviewPending, isFalse);
      expect(book.tagVocabVersion, isNull);

      final idxRows = await migrated
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' AND name = 'idx_books_tag_review_pending'",
          )
          .get();
      expect(idxRows, hasLength(1));
      await migrated.close();
    });
  });
}