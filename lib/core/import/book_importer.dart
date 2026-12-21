import 'dart:isolate';

import 'package:drift/drift.dart';

import '../data/database.dart';
import 'file_fingerprint.dart';
import 'file_name_parser.dart';
import 'file_source.dart';
import 'txt_parser.dart';

/// 单个文件的导入结局。UI 要能分别告诉用户「新增 / 已存在 / 未变化 / 失败」。
enum ImportStatus { added, duplicate, unchanged, failed, unsupported }

class ImportItemResult {
  const ImportItemResult({
    required this.displayPath,
    required this.status,
    this.bookId,
    this.message,
  });

  final String displayPath;
  final ImportStatus status;
  final int? bookId;
  final String? message;

  bool get isSuccess => status == ImportStatus.added;
}

class ImportReport {
  const ImportReport(this.items);

  final List<ImportItemResult> items;

  int get total => items.length;

  int count(ImportStatus status) =>
      items.where((i) => i.status == status).length;

  int get addedCount => count(ImportStatus.added);

  List<int> get addedBookIds => [
        for (final item in items)
          if (item.status == ImportStatus.added && item.bookId != null)
            item.bookId!,
      ];

  bool get hasFailure => count(ImportStatus.failed) > 0;
}

/// 顶层函数：在独立 isolate 中计算字节 SHA-256，避免大文件阻塞 UI 帧。
Future<String> hashBytesInIsolate(Uint8List bytes) =>
    Isolate.run(() => FileFingerprint.ofBytes(bytes));

/// 顶层函数：把解析丢进独立 isolate 执行（避免闭包隐式捕获 `this`）。
Future<ParsedBook> parseTxtInIsolate(Uint8List bytes, {String? forceEncoding}) =>
    Isolate.run(() => parseTxtBytes(bytes, forceEncoding: forceEncoding));

/// 导入编排：扫描 → 增量跳过 → 哈希去重 → Isolate 解析 → 事务入库。
class BookImporter {
  BookImporter(this.db, {this.parseInIsolate = true});

  final AppDatabase db;

  /// 测试里可关掉，用于在失败时定位是解析问题还是 isolate 边界问题。
  final bool parseInIsolate;

  Future<ImportReport> importFrom(
    FileSource source, {
    void Function(int done, int total)? onProgress,
  }) async {
    final files = await source.list();
    final items = <ImportItemResult>[];
    for (var i = 0; i < files.length; i++) {
      items.add(await _importOne(source, files[i]));
      onProgress?.call(i + 1, files.length);
    }
    return ImportReport(items);
  }

  /// 按用户新指定的编码重新解析并更新章节索引（不删书、不丢标签与进度）。
  Future<void> reindexWithEncoding(
    int bookId,
    Uint8List bytes,
    String encoding,
  ) async {
    final parsed = parseInIsolate
        ? await parseTxtInIsolate(bytes, forceEncoding: encoding)
        : parseTxtBytes(bytes, forceEncoding: encoding);
    await db.transaction(() async {
      await (db.update(db.books)..where((b) => b.id.equals(bookId))).write(
        BooksCompanion(
          encoding: Value(parsed.encodingLabel),
          wordCount: Value(parsed.charLength),
          chapterCount: Value(parsed.chapters.length),
          contentHash: Value(parsed.contentHash),
          indexVersion: const Value(2),
        ),
      );
      await (db.delete(db.chapters)..where((c) => c.bookId.equals(bookId)))
          .go();
      await _insertChapters(bookId, parsed.chapters);
    });
  }

  Future<ImportItemResult> _importOne(FileSource source, SourceFile file) async {
    if (!file.isTxt) {
      return ImportItemResult(
        displayPath: file.displayPath,
        status: ImportStatus.unsupported,
        message: '暂只支持 .txt',
      );
    }

    try {
      // 1) 增量：标识 + 大小 + 修改时间都没变，连文件都不用读（含已记录的重复副本）。
      final existing = await _findBySource(file);
      if (existing != null) {
        return ImportItemResult(
          displayPath: file.displayPath,
          status: ImportStatus.unchanged,
          bookId: existing.canonicalId ?? existing.id,
        );
      }

      // 2) 读取字节；空文件直接判失败（AC-07）。
      final bytes = await source.readBytes(file);
      if (bytes.isEmpty) {
        return ImportItemResult(
          displayPath: file.displayPath,
          status: ImportStatus.failed,
          message: '文件为空',
        );
      }

      // 在 isolate 中计算字节 SHA-256。
      final hash = parseInIsolate
          ? await hashBytesInIsolate(bytes)
          : FileFingerprint.ofBytes(bytes);

      // 3) 同路径/URI 文件是否已被原地修改？
      final samePath = await _findByIdentity(file);
      if (samePath != null && samePath.fileHash == hash) {
        // 仅 mtime 变化而内容未变：刷新元数据，下次复扫直接跳过。
        await (db.update(db.books)..where((b) => b.id.equals(samePath.id)))
            .write(BooksCompanion(
          fileSize: Value(file.sizeBytes),
          sourceModified: Value(file.modified),
        ));
        return ImportItemResult(
          displayPath: file.displayPath,
          status: ImportStatus.duplicate,
          bookId: samePath.canonicalId ?? samePath.id,
          message: '内容未变化（已更新修改时间）',
        );
      }

      // 4) L1 完全重复：字节级 SHA-256 命中其他已有主记录。
      //    写入 canonicalId 副记录 + duplicate_links（confirmed=1），
      //    这样书库只显示 1 本，且下次复扫可直接按 mtime 跳过，不再重复读盘算哈希。
      final duplicate = await _findByFileHash(hash, excludeId: samePath?.id);
      if (duplicate != null) {
        final canonicalId = duplicate.canonicalId ?? duplicate.id;
        final meta = FileNameParser.parse(file.displayPath);
        await db.transaction(() async {
          int shadowId;
          if (samePath != null) {
            shadowId = samePath.id;
            await (db.update(db.books)..where((b) => b.id.equals(shadowId)))
                .write(BooksCompanion(
              fileHash: Value(hash),
              fileSize: Value(file.sizeBytes),
              sourceModified: Value(file.modified),
              canonicalId: Value(canonicalId),
            ));
            await (db.delete(db.chapters)
                  ..where((c) => c.bookId.equals(shadowId)))
                .go();
          } else {
            shadowId = await db.into(db.books).insert(BooksCompanion.insert(
                  title: meta.title,
                  author: Value(meta.author),
                  filePath: file.displayPath,
                  fileUri: Value(file.uri),
                  fileHash: hash,
                  fileSize: file.sizeBytes,
                  format: 'txt',
                  encoding: duplicate.encoding,
                  canonicalId: Value(canonicalId),
                  addedAt: DateTime.now(),
                  sourceModified: Value(file.modified),
                  indexVersion: const Value(2),
                ));
          }
          if (shadowId != canonicalId) {
            await db.into(db.duplicateLinks).insertOnConflictUpdate(
                  DuplicateLinksCompanion.insert(
                    bookId: shadowId,
                    canonicalId: canonicalId,
                    matchType: 'hash',
                    similarity: 1.0,
                    confirmed: 1,
                  ),
                );
          }
        });
        return ImportItemResult(
          displayPath: file.displayPath,
          status: ImportStatus.duplicate,
          bookId: canonicalId,
          message: '内容与《${duplicate.title}》完全一致',
        );
      }

      // 5) 解码 + 清洗 + 分章 + 原始字节偏移换算
      final parsed = parseInIsolate
          ? await parseTxtInIsolate(bytes)
          : parseTxtBytes(bytes);
      if (parsed.chapters.isEmpty) {
        return ImportItemResult(
          displayPath: file.displayPath,
          status: ImportStatus.failed,
          message: '未解析出有效正文内容',
        );
      }

      // 6) 事务入库（同路径修改则原地更新，不产生重复书）
      final meta = FileNameParser.parse(file.displayPath);
      late int bookId;
      await db.transaction(() async {
        if (samePath != null) {
          bookId = samePath.id;
          await (db.update(db.books)..where((b) => b.id.equals(bookId)))
              .write(BooksCompanion(
            title: Value(meta.title),
            author: Value(meta.author),
            fileHash: Value(hash),
            contentHash: Value(parsed.contentHash),
            fileSize: Value(file.sizeBytes),
            encoding: Value(parsed.encodingLabel),
            wordCount: Value(parsed.charLength),
            chapterCount: Value(parsed.chapters.length),
            canonicalId: const Value(null),
            sourceModified: Value(file.modified),
            indexVersion: const Value(2),
          ));
          await (db.delete(db.chapters)..where((c) => c.bookId.equals(bookId)))
              .go();
        } else {
          bookId = await db.into(db.books).insert(BooksCompanion.insert(
                title: meta.title,
                author: Value(meta.author),
                filePath: file.displayPath,
                fileUri: Value(file.uri),
                fileHash: hash,
                contentHash: Value(parsed.contentHash),
                fileSize: file.sizeBytes,
                format: 'txt',
                encoding: parsed.encodingLabel,
                wordCount: Value(parsed.charLength),
                chapterCount: Value(parsed.chapters.length),
                addedAt: DateTime.now(),
                sourceModified: Value(file.modified),
                indexVersion: const Value(2),
              ));
        }
        await _insertChapters(bookId, parsed.chapters);

        // L2/近似重复：清洗后正文哈希一致 → 写入待确认链接（confirmed=0），绝不自动合并。
        final near = await _findByContentHash(
          parsed.contentHash,
          excludeId: bookId,
        );
        if (near != null) {
          final targetId = near.canonicalId ?? near.id;
          if (targetId != bookId) {
            await db.into(db.duplicateLinks).insertOnConflictUpdate(
                  DuplicateLinksCompanion.insert(
                    bookId: bookId,
                    canonicalId: targetId,
                    matchType: 'text_hash',
                    similarity: 1.0,
                    confirmed: 0,
                  ),
                );
          }
        }
      });

      return ImportItemResult(
        displayPath: file.displayPath,
        status: ImportStatus.added,
        bookId: bookId,
        message: samePath != null ? '已更新 · ${parsed.note}' : parsed.note,
      );
    } catch (e) {
      return ImportItemResult(
        displayPath: file.displayPath,
        status: ImportStatus.failed,
        message: e.toString(),
      );
    }
  }

  Future<void> _insertChapters(int bookId, List<ParsedChapter> chapters) {
    return db.batch((b) {
      b.insertAll(
        db.chapters,
        [
          for (var i = 0; i < chapters.length; i++)
            ChaptersCompanion.insert(
              bookId: bookId,
              idx: i,
              title: chapters[i].title,
              charStart: Value(chapters[i].charStart),
              charEnd: Value(chapters[i].charEnd),
              byteStart: chapters[i].byteStart,
              byteEnd: chapters[i].byteEnd,
            ),
        ],
      );
    });
  }

  Future<Book?> _findBySource(SourceFile file) async {
    final query = db.select(db.books)
      ..where((b) =>
          b.fileUri.equals(file.identity) | b.filePath.equals(file.identity))
      ..where((b) => b.fileSize.equals(file.sizeBytes))
      ..limit(1);
    final modified = file.modified;
    if (modified != null) {
      query.where((b) => b.sourceModified.equals(modified));
    } else {
      query.where((b) => b.sourceModified.isNull());
    }
    final rows = await query.get();
    return rows.isEmpty ? null : rows.first;
  }

  Future<Book?> _findByIdentity(SourceFile file) async {
    final rows = await (db.select(db.books)
          ..where((b) =>
              b.fileUri.equals(file.identity) | b.filePath.equals(file.identity))
          ..limit(1))
        .get();
    return rows.isEmpty ? null : rows.first;
  }

  Future<Book?> _findByFileHash(String hash, {int? excludeId}) async {
    final query = db.select(db.books)
      ..where((b) => b.fileHash.equals(hash))
      ..orderBy([(b) => OrderingTerm.asc(b.id)])
      ..limit(1);
    if (excludeId != null) {
      query.where((b) => b.id.equals(excludeId).not());
    }
    final rows = await query.get();
    return rows.isEmpty ? null : rows.first;
  }

  Future<Book?> _findByContentHash(String contentHash, {int? excludeId}) async {
    final query = db.select(db.books)
      ..where((b) =>
          b.contentHash.equals(contentHash) & b.canonicalId.isNull())
      ..orderBy([(b) => OrderingTerm.asc(b.id)])
      ..limit(1);
    if (excludeId != null) {
      query.where((b) => b.id.equals(excludeId).not());
    }
    final rows = await query.get();
    return rows.isEmpty ? null : rows.first;
  }
}
