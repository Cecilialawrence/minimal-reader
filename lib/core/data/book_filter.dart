import 'package:drift/drift.dart' as drift;

import 'database.dart';

/// 书库筛选条件。
///
/// 语义刻意分成两种，因为「包含」和「排除」在用户心里不是对称的：
/// - 包含多选 = **AND**（同时具备这些标签）——「升级流 + 无女主」才是精确的子集；
/// - 排除多选 = **OR**（命中任意一个就排除）——「不要系统流，也不要无限流」；
/// - [onlyUncategorized] = 仅显示尚未打任何正式标签的书（F12「未归类」视图）。
/// - [onlyPendingReview] = 仅显示 AI 低置信度或触发校验告警、待人工确认的书。
class BookFilter {
  const BookFilter({
    this.includeTagIds = const {},
    this.excludeTagIds = const {},
    this.onlyUncategorized = false,
    this.onlyPendingReview = false,
  });

  final Set<int> includeTagIds;
  final Set<int> excludeTagIds;
  final bool onlyUncategorized;
  final bool onlyPendingReview;

  bool get isEmpty =>
      includeTagIds.isEmpty &&
      excludeTagIds.isEmpty &&
      !onlyUncategorized &&
      !onlyPendingReview;

  bool get isNotEmpty => !isEmpty;

  /// 切换「包含」：与「排除」「未归类」「待确认」自动互斥。
  BookFilter toggleInclude(int tagId) {
    final nextInclude = {...includeTagIds};
    final added = nextInclude.add(tagId);
    if (!added) nextInclude.remove(tagId);
    final nextExclude =
        added ? excludeTagIds.difference({tagId}) : excludeTagIds;
    return BookFilter(
      includeTagIds: nextInclude,
      excludeTagIds: nextExclude,
      onlyUncategorized: false,
      onlyPendingReview: false,
    );
  }

  /// 切换「排除」：与「包含」「未归类」「待确认」自动互斥。
  BookFilter toggleExclude(int tagId) {
    final nextExclude = {...excludeTagIds};
    final added = nextExclude.add(tagId);
    if (!added) nextExclude.remove(tagId);
    final nextInclude =
        added ? includeTagIds.difference({tagId}) : includeTagIds;
    return BookFilter(
      includeTagIds: nextInclude,
      excludeTagIds: nextExclude,
      onlyUncategorized: false,
      onlyPendingReview: false,
    );
  }

  BookFilter toggleUncategorized() {
    if (onlyUncategorized) return const BookFilter();
    return const BookFilter(onlyUncategorized: true);
  }

  BookFilter togglePendingReview() {
    if (onlyPendingReview) return const BookFilter();
    return const BookFilter(onlyPendingReview: true);
  }

  BookFilter clear() => const BookFilter();

  @override
  bool operator ==(Object other) =>
      other is BookFilter &&
      other.onlyUncategorized == onlyUncategorized &&
      other.onlyPendingReview == onlyPendingReview &&
      _sameSet(other.includeTagIds, includeTagIds) &&
      _sameSet(other.excludeTagIds, excludeTagIds);

  @override
  int get hashCode => Object.hash(
        onlyUncategorized,
        onlyPendingReview,
        Object.hashAll(includeTagIds.toList()..sort()),
        Object.hashAll(excludeTagIds.toList()..sort()),
      );

  static bool _sameSet(Set<int> a, Set<int> b) =>
      a.length == b.length && a.containsAll(b);
}

/// 书库查询：使用单条参数化 SQL 子查询，避免 N+1 与 `IN (...)` 参数上限问题。
class BookQueries {
  BookQueries._();

  static String _escapeLike(String input) =>
      input.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  static void _applyWhere(
    AppDatabase db,
    drift.SimpleSelectStatement<$BooksTable, Book> select, {
    required BookFilter filter,
    required String query,
    required bool includeDuplicates,
  }) {
    if (!includeDuplicates) {
      select.where((t) => t.canonicalId.isNull());
    }

    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final pattern = '%${_escapeLike(q)}%';
      final freeMatch = db.selectOnly(db.freeTags)
        ..addColumns([db.freeTags.bookId])
        ..where(db.freeTags.name.lower().like(pattern, escapeChar: r'\'));
      select.where(
        (t) =>
            t.title.lower().like(pattern, escapeChar: r'\') |
            t.author.lower().like(pattern, escapeChar: r'\') |
            t.id.isInQuery(freeMatch),
      );
    }

    if (filter.onlyUncategorized) {
      final taggedIds = db.selectOnly(db.bookTags)
        ..addColumns([db.bookTags.bookId]);
      select.where((t) => t.id.isNotInQuery(taggedIds));
    }
    if (filter.onlyPendingReview) {
      select.where((t) => t.tagReviewPending.equals(true));
    }
    if (filter.onlyUncategorized || filter.onlyPendingReview) {
      return;
    }

    for (final tagId in filter.includeTagIds) {
      final matching = db.selectOnly(db.bookTags)
        ..addColumns([db.bookTags.bookId])
        ..where(db.bookTags.tagId.equals(tagId));
      select.where((t) => t.id.isInQuery(matching));
    }

    if (filter.excludeTagIds.isNotEmpty) {
      final excluded = db.selectOnly(db.bookTags)
        ..addColumns([db.bookTags.bookId])
        ..where(db.bookTags.tagId.isIn(filter.excludeTagIds.toList()));
      select.where((t) => t.id.isNotInQuery(excluded));
    }
  }

  /// 分页查询书库（默认过滤已自动合并的重复副记录）。
  static Future<List<Book>> books(
    AppDatabase db, {
    BookFilter filter = const BookFilter(),
    String query = '',
    int limit = 100,
    int offset = 0,
    bool includeDuplicates = false,
  }) {
    // 若调用方直接构造了同时包含与排除同一标签的 filter，直接返回空集。
    if (!filter.onlyUncategorized &&
        !filter.onlyPendingReview &&
        filter.includeTagIds.intersection(filter.excludeTagIds).isNotEmpty) {
      return Future.value(const []);
    }

    final stmt = db.select(db.books)
      ..orderBy([
        (t) => drift.OrderingTerm.desc(t.addedAt),
        (t) => drift.OrderingTerm.desc(t.id),
      ])
      ..limit(limit, offset: offset);
    _applyWhere(
      db,
      stmt,
      filter: filter,
      query: query,
      includeDuplicates: includeDuplicates,
    );
    return stmt.get();
  }

  /// 返回满足筛选与搜索条件的全部书籍 id（供「随机挑一本」跨页抽取）。
  static Future<List<int>> matchingIds(
    AppDatabase db, {
    BookFilter filter = const BookFilter(),
    String query = '',
  }) async {
    if (!filter.onlyUncategorized &&
        !filter.onlyPendingReview &&
        filter.includeTagIds.intersection(filter.excludeTagIds).isNotEmpty) {
      return const [];
    }
    final stmt = db.selectOnly(db.books)..addColumns([db.books.id]);
    stmt.where(db.books.canonicalId.isNull());

    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final pattern = '%${_escapeLike(q)}%';
      final freeMatch = db.selectOnly(db.freeTags)
        ..addColumns([db.freeTags.bookId])
        ..where(db.freeTags.name.lower().like(pattern, escapeChar: r'\'));
      stmt.where(
        db.books.title.lower().like(pattern, escapeChar: r'\') |
            db.books.author.lower().like(pattern, escapeChar: r'\') |
            db.books.id.isInQuery(freeMatch),
      );
    }
    if (filter.onlyUncategorized) {
      final taggedIds = db.selectOnly(db.bookTags)
        ..addColumns([db.bookTags.bookId]);
      stmt.where(db.books.id.isNotInQuery(taggedIds));
    }
    if (filter.onlyPendingReview) {
      stmt.where(db.books.tagReviewPending.equals(true));
    }
    if (!filter.onlyUncategorized && !filter.onlyPendingReview) {
      for (final tagId in filter.includeTagIds) {
        final matching = db.selectOnly(db.bookTags)
          ..addColumns([db.bookTags.bookId])
          ..where(db.bookTags.tagId.equals(tagId));
        stmt.where(db.books.id.isInQuery(matching));
      }
      if (filter.excludeTagIds.isNotEmpty) {
        final excluded = db.selectOnly(db.bookTags)
          ..addColumns([db.bookTags.bookId])
          ..where(db.bookTags.tagId.isIn(filter.excludeTagIds.toList()));
        stmt.where(db.books.id.isNotInQuery(excluded));
      }
    }
    final rows = await stmt.get();
    return [for (final r in rows) r.read(db.books.id)!];
  }

  /// 待人工确认的主记录数量（供书库页快捷入口展示）。
  static Future<int> pendingReviewCount(AppDatabase db) async {
    final row = await db.customSelect(
      'SELECT COUNT(*) AS cnt FROM books '
      'WHERE canonical_id IS NULL AND tag_review_pending = 1',
    ).getSingle();
    return row.read<int>('cnt');
  }

  /// 待人工确认的主记录列表（按置信度升序，最不确定的排在最前）。
  static Future<List<Book>> pendingReviewBooks(AppDatabase db) {
    return (db.select(db.books)
          ..where(
            (t) => t.canonicalId.isNull() & t.tagReviewPending.equals(true),
          )
          ..orderBy([
            (t) => drift.OrderingTerm.asc(t.tagConfidence),
            (t) => drift.OrderingTerm.desc(t.addedAt),
            (t) => drift.OrderingTerm.desc(t.id),
          ]))
        .get();
  }

  /// 所有尚未打任何正式标签的主记录 id（供「一键为未归类书打标」入队）。
  static Future<List<int>> untaggedCanonicalIds(AppDatabase db) async {
    final taggedIds = db.selectOnly(db.bookTags)
      ..addColumns([db.bookTags.bookId]);
    final stmt = db.selectOnly(db.books)
      ..addColumns([db.books.id])
      ..where(db.books.canonicalId.isNull() & db.books.id.isNotInQuery(taggedIds))
      ..orderBy([drift.OrderingTerm.asc(db.books.id)]);
    final rows = await stmt.get();
    return [for (final r in rows) r.read(db.books.id)!];
  }

  /// 最近阅读的一本主记录（供书库顶部「继续阅读」入口）。
  static Future<Book?> lastReadBook(AppDatabase db) async {
    final rows = await (db.select(db.books)
          ..where((t) => t.canonicalId.isNull() & t.lastReadAt.isNotNull())
          ..orderBy([(t) => drift.OrderingTerm.desc(t.lastReadAt)])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : rows.first;
  }

  /// 某本书的标签（含自由标签），用于列表展示与打标回显。
  static Future<List<String>> tagNamesOf(AppDatabase db, int bookId) async {
    final manual = await (db.selectOnly(db.bookTags)
          ..addColumns([db.tags.name])
          ..join([
            drift.innerJoin(
              db.tags,
              db.tags.id.equalsExp(db.bookTags.tagId),
            ),
          ])
          ..where(db.bookTags.bookId.equals(bookId)))
        .get();
    final free = await (db.select(db.freeTags)
          ..where((t) => t.bookId.equals(bookId)))
        .get();

    final names = <String>{
      for (final row in manual) row.read(db.tags.name) ?? '',
      for (final row in free) row.name,
    }..remove('');
    return names.toList()..sort();
  }
}
