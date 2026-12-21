import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'database.g.dart';

class Books extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get author => text().nullable()();
  TextColumn get filePath => text()();
  TextColumn get fileUri => text().nullable()();
  TextColumn get fileHash => text()();

  /// 清洗后正文的 SHA-256，用于「同书不同水印/编码」的疑似重复判定。
  TextColumn get contentHash => text().nullable()();

  IntColumn get fileSize => integer()();
  TextColumn get format => text()();
  TextColumn get encoding => text()();
  IntColumn get wordCount => integer().withDefault(const Constant(0))();
  IntColumn get chapterCount => integer().withDefault(const Constant(0))();

  /// 去重后的主记录 id；null 表示自身即主记录。
  IntColumn get canonicalId => integer().nullable()();
  DateTimeColumn get addedAt => dateTime()();
  DateTimeColumn get lastReadAt => dateTime().nullable()();

  /// 源文件最后修改时间，用于增量扫描：同 uri + 同 size + 同 mtime 视为未变，跳过重读。
  DateTimeColumn get sourceModified => dateTime().nullable()();

  /// 章节偏移索引版本：
  /// - 1：旧版（`byteStart/byteEnd` 基于清洗后文本推算，不可直接 seek 源文件）
  /// - 2：新版（`byteStart/byteEnd` 为源文件真实字节区间，支持按章 seek 懒加载）
  IntColumn get indexVersion => integer().withDefault(const Constant(1))();

  /// AI 最近一次打标的整体置信度（0~1）；未打标或纯手动为 null。
  RealColumn get tagConfidence => real().nullable()();

  /// AI 最近一次打标的一句话依据，供待确认队列与打标面板展示。
  TextColumn get tagReason => text().nullable()();

  /// AI 最近一次打标使用的受控词表版本（如 `1.4`）。
  TextColumn get tagVocabVersion => text().nullable()();

  /// 是否需要人工复核（低置信度 < 0.6、丢弃词表外标签或层级/互斥冲突）。
  BoolColumn get tagReviewPending =>
      boolean().withDefault(const Constant(false))();
}

/// 章节定位同时保存两套坐标：
///
/// - [charStart]/[charEnd]：**清洗后全文**中的字符区间，供全量文本加载模式与测试切片使用。
/// - [byteStart]/[byteEnd]：**源文件原始字节流**中的真实字节区间 `[byteStart, byteEnd)`
///   （当 `books.indexVersion >= 2` 时保证准确，含 BOM 之后偏移），供按章 seek 懒加载使用。
class Chapters extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  IntColumn get idx => integer()();
  TextColumn get title => text()();
  IntColumn get charStart => integer().withDefault(const Constant(0))();
  IntColumn get charEnd => integer().withDefault(const Constant(0))();
  IntColumn get byteStart => integer()();
  IntColumn get byteEnd => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {bookId, idx},
      ];
}

class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// 英文层级：`l1` | `genre` | `structure` | `romance`
  TextColumn get layer => text()();
  BoolColumn get deprecated => boolean().withDefault(const Constant(false))();
  TextColumn get vocabVersion => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {name, layer},
      ];
}

class BookTags extends Table {
  IntColumn get bookId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  IntColumn get tagId =>
      integer().references(Tags, #id, onDelete: KeyAction.cascade)();
  TextColumn get source => text()();
  RealColumn get confidence => real()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {bookId, tagId};
}

class FreeTags extends Table {
  IntColumn get bookId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {bookId, name};
}

class ReadingProgressEntries extends Table {
  IntColumn get bookId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterIdx => integer()();
  IntColumn get charOffset => integer()();
  TextColumn get anchorChapterTitle => text().nullable()();
  TextColumn get anchorText => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {bookId};
}

class DuplicateLinks extends Table {
  IntColumn get bookId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  @ReferenceName('canonicalDuplicateLinks')
  IntColumn get canonicalId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get matchType => text()();
  RealColumn get similarity => real()();

  /// 1 = 自动合并（强证据） | 0 = 疑似待确认 | -1 = 用户否决
  IntColumn get confirmed => integer()();

  @override
  Set<Column> get primaryKey => {bookId, canonicalId};
}

class TagJobs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get status => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class BookImages extends Table {
  IntColumn get bookId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get src => text()();
  TextColumn get filePath => text()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();

  @override
  Set<Column> get primaryKey => {bookId, src};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [
  Books,
  Chapters,
  Tags,
  BookTags,
  FreeTags,
  ReadingProgressEntries,
  DuplicateLinks,
  TagJobs,
  BookImages,
  Settings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(chapters, chapters.charStart);
            await m.addColumn(chapters, chapters.charEnd);
            await m.addColumn(books, books.sourceModified);
          }
          if (from < 3) {
            await m.addColumn(books, books.contentHash);
            await m.addColumn(books, books.indexVersion);
            // 清理可能存在的孤儿去重引用，再重建表以启用 canonicalId 外键级联
            await customStatement(
              'DELETE FROM duplicate_links '
              'WHERE canonical_id NOT IN (SELECT id FROM books)',
            );
            await m.alterTable(TableMigration(duplicateLinks));
            await _migrateTagLayers();
          }
          if (from < 4) {
            await m.addColumn(books, books.tagConfidence);
            await m.addColumn(books, books.tagReason);
            await m.addColumn(books, books.tagVocabVersion);
            await m.addColumn(books, books.tagReviewPending);
          }
          if (from < 4) {
            // 统一在所有列新增完成后建索引，避免 v2→v4 跨版本升级时引用尚未添加的新列。
            await _createIndexes();
          }
        },
        beforeOpen: (details) async {
          // SQLite 默认关闭外键约束，不开则级联删除不生效。
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_books_canonical_id ON books(canonical_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_books_file_hash ON books(file_hash)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_books_content_hash ON books(content_hash)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_books_file_uri ON books(file_uri)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_books_file_path ON books(file_path)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_book_tags_tag_id ON book_tags(tag_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tag_jobs_status ON tag_jobs(status)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_books_tag_review_pending '
      'ON books(tag_review_pending)',
    );
  }

  /// 将旧版中文 `tags.layer`（如 `'题材'`）统一迁移为英文层级，
  /// 并与已存在的同名英文层级标签安全合并 `book_tags`。
  Future<void> _migrateTagLayers() async {
    const structureNames = {'升级流', '系统流', '无敌流', '热血', '轻松', '慢热'};
    const romanceNames = {'无女主', '单女主'};
    const legacyMap = {
      '大类': 'l1',
      '题材': 'genre',
      '结构': 'structure',
      '流派结构': 'structure',
      '感情线': 'romance',
    };

    final all = await customSelect('SELECT id, name, layer FROM tags').get();
    for (final row in all) {
      final id = row.read<int>('id');
      final name = row.read<String>('name');
      final layer = row.read<String>('layer');
      final mapped = legacyMap[layer];
      if (mapped == null) continue;

      final String targetLayer;
      if (structureNames.contains(name)) {
        targetLayer = 'structure';
      } else if (romanceNames.contains(name)) {
        targetLayer = 'romance';
      } else {
        targetLayer = mapped;
      }

      final existing = await customSelect(
        'SELECT id FROM tags WHERE name = ? AND layer = ? AND id != ?',
        variables: [
          Variable.withString(name),
          Variable.withString(targetLayer),
          Variable.withInt(id),
        ],
      ).getSingleOrNull();

      if (existing != null) {
        final targetId = existing.read<int>('id');
        await customStatement(
          'INSERT OR IGNORE INTO book_tags '
          '(book_id, tag_id, source, confidence, created_at) '
          'SELECT book_id, ?, source, confidence, created_at '
          'FROM book_tags WHERE tag_id = ?',
          [targetId, id],
        );
        // 迁移期间 PRAGMA foreign_keys 可能尚未开启，需显式清理旧关联行，避免残留孤儿 book_tags。
        await customStatement('DELETE FROM book_tags WHERE tag_id = ?', [id]);
        await customStatement('DELETE FROM tags WHERE id = ?', [id]);
      } else {
        await customStatement(
          'UPDATE tags SET layer = ? WHERE id = ?',
          [targetLayer, id],
        );
      }
    }
  }
}
