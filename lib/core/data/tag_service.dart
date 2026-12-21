import 'package:drift/drift.dart';

import '../domain/tag.dart';
import 'database.dart';

/// 标签读写。手动打标统一走这里，保证 `source` 与幂等语义一致。
class TagService {
  TagService._();

  /// 全部标签，按层级顺序与名称排序。
  static Future<List<Tag>> allTags(
    AppDatabase db, {
    bool includeDeprecated = false,
  }) async {
    final stmt = db.select(db.tags);
    if (!includeDeprecated) {
      stmt.where((t) => t.deprecated.equals(false));
    }
    final rows = await stmt.get();
    const order = {'l1': 0, 'genre': 1, 'structure': 2, 'romance': 3};
    rows.sort((a, b) {
      final la = order[a.layer] ?? 99;
      final lb = order[b.layer] ?? 99;
      if (la != lb) return la.compareTo(lb);
      return a.name.compareTo(b.name);
    });
    return rows;
  }

  /// 某本书已打的标签 id。
  static Future<Set<int>> tagIdsOf(AppDatabase db, int bookId) async {
    final rows = await (db.select(db.bookTags)
          ..where((t) => t.bookId.equals(bookId)))
        .get();
    return rows.map((row) => row.tagId).toSet();
  }

  /// 打上（[on] = true）或取消一个标签。重复调用结果一致。
  ///
  /// 手动调整后默认将 `books.tagReviewPending` 清零（表示用户已审阅）。
  static Future<void> setTag(
    AppDatabase db, {
    required int bookId,
    required int tagId,
    required bool on,
    bool clearReviewPending = true,
  }) async {
    await db.transaction(() async {
      if (!on) {
        await (db.delete(db.bookTags)
              ..where((t) => t.bookId.equals(bookId) & t.tagId.equals(tagId)))
            .go();
      } else {
        await db.into(db.bookTags).insertOnConflictUpdate(
              BookTagsCompanion.insert(
                bookId: bookId,
                tagId: tagId,
                source: TagSource.manual.name,
                confidence: 1.0,
                createdAt: DateTime.now(),
              ),
            );
      }
      if (clearReviewPending) {
        await (db.update(db.books)..where((b) => b.id.equals(bookId)))
            .write(const BooksCompanion(tagReviewPending: Value(false)));
      }
    });
  }

  /// 确认保留当前 AI 标签（不改动标签内容，仅清除待确认状态）。
  static Future<void> markReviewConfirmed(AppDatabase db, int bookId) async {
    await (db.update(db.books)..where((b) => b.id.equals(bookId)))
        .write(const BooksCompanion(tagReviewPending: Value(false)));
  }

  /// 按名字新建标签；同名同层已存在时直接返回它，不重复创建。
  /// [layer] 统一使用英文枚举名（`l1` / `genre` / `structure` / `romance`）。
  static Future<Tag> createTag(
    AppDatabase db,
    String name, {
    String layer = 'genre',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('标签名不能为空');
    }
    final normalizedLayer = TagLayer.fromName(layer).name;
    final existing = await (db.select(db.tags)
          ..where(
            (t) => t.name.equals(trimmed) & t.layer.equals(normalizedLayer),
          ))
        .getSingleOrNull();
    if (existing != null) return existing;

    final id = await db.into(db.tags).insert(
          TagsCompanion.insert(
            name: trimmed,
            layer: normalizedLayer,
            vocabVersion: 'manual',
          ),
        );
    return (db.select(db.tags)..where((t) => t.id.equals(id))).getSingle();
  }

  /// 一次取出「书 id → 去重排序后的标签名列表」，供书库列表展示。
  static Future<Map<int, List<String>>> tagNamesByBook(AppDatabase db) async {
    final sets = <int, Set<String>>{};

    final joined = db.select(db.bookTags).join([
      innerJoin(db.tags, db.tags.id.equalsExp(db.bookTags.tagId)),
    ]);
    for (final row in await joined.get()) {
      final bookId = row.readTable(db.bookTags).bookId;
      final name = row.readTable(db.tags).name;
      if (name.isNotEmpty) {
        sets.putIfAbsent(bookId, () => <String>{}).add(name);
      }
    }

    for (final free in await db.select(db.freeTags).get()) {
      if (free.name.isNotEmpty) {
        sets.putIfAbsent(free.bookId, () => <String>{}).add(free.name);
      }
    }

    return {
      for (final entry in sets.entries)
        entry.key: (entry.value.toList()..sort()),
    };
  }

  /// 一次取出「书 id → 阅读进度」，供书库列表显示阅读进度。
  static Future<Map<int, ReadingProgressEntry>> progressByBook(
    AppDatabase db,
  ) async {
    final rows = await db.select(db.readingProgressEntries).get();
    return {for (final row in rows) row.bookId: row};
  }
}
