import 'package:drift/drift.dart' show Value;

import 'database.dart';

/// 书库记录操作。
class BookService {
  BookService._();

  /// 从书库移出：只删库内记录，**不删源文件**。
  ///
  /// 依赖 `PRAGMA foreign_keys = ON`（database.dart 的 beforeOpen 已开启）：
  /// chapters / book_tags / free_tags / reading_progress_entries / duplicate_links 等随书级联删除。
  /// 同时删除指向该主记录的去重副记录。
  static Future<void> removeFromLibrary(AppDatabase db, int bookId) async {
    await db.transaction(() async {
      await (db.delete(db.books)..where((t) => t.canonicalId.equals(bookId)))
          .go();
      await (db.delete(db.books)..where((t) => t.id.equals(bookId))).go();
    });
  }

  /// 手动切换书籍编码（F3 / AC-03），持久化供下次打开复用。
  static Future<void> updateEncoding(
    AppDatabase db,
    int bookId,
    String encoding,
  ) async {
    await (db.update(db.books)..where((t) => t.id.equals(bookId)))
        .write(BooksCompanion(encoding: Value(encoding)));
  }

  /// 按书名/作者过滤（不区分大小写）。空关键词返回原列表。
  static List<Book> filterByQuery(List<Book> books, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return books;
    return books
        .where((b) =>
            b.title.toLowerCase().contains(q) ||
            (b.author ?? '').toLowerCase().contains(q))
        .toList();
  }
}
