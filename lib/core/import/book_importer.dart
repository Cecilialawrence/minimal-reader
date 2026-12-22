import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;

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

/// 单次 Isolate 分析结果：同时返回文件 SHA-256 与解析结果。
/// 若命中 [knownFileHashes]（L1 重复或仅 mtime 变动），跳过解析直接返回 `parsed == null`。
class _AnalyzeResult {
  const _AnalyzeResult({required this.fileHash, required this.parsed});

  final String fileHash;
  final ParsedBook? parsed;
}

/// 顶层函数：在单个独立 Isolate 中零拷贝完成「SHA-256 哈希 + 按需解析」。
Future<_AnalyzeResult> _analyzeBytesInIsolate(
  Uint8List bytes,
  Set<String> knownFileHashes,
) {
  final transferable = TransferableTypedData.fromList([bytes]);
  return Isolate.run(() {
    final data = transferable.materialize().asUint8List();
    final hash = FileFingerprint.ofBytes(data);
    if (knownFileHashes.contains(hash)) {
      return _AnalyzeResult(fileHash: hash, parsed: null);
    }
    return _AnalyzeResult(fileHash: hash, parsed: parseTxtBytes(data));
  });
}

/// 顶层函数：在独立 isolate 中计算字节 SHA-256，避免大文件阻塞 UI 帧。
Future<String> hashBytesInIsolate(Uint8List bytes) =>
    Isolate.run(() => FileFingerprint.ofBytes(bytes));

/// 顶层函数：把解析丢进独立 isolate 执行（避免闭包隐式捕获 `this`）。
Future<ParsedBook> parseTxtInIsolate(Uint8List bytes, {String? forceEncoding}) {
  final transferable = TransferableTypedData.fromList([bytes]);
  return Isolate.run(() {
    final data = transferable.materialize().asUint8List();
    return parseTxtBytes(data, forceEncoding: forceEncoding);
  });
}

/// 导入编排：预载索引 → O(1) 增量跳过 → 多核并发（零拷贝单 Isolate 哈希+解析）→ 串行事务入库。
class BookImporter {
  BookImporter(
    this.db, {
    this.parseInIsolate = true,
    this.concurrency = 3,
  });

  final AppDatabase db;

  /// 测试里可关掉，用于在失败时定位是解析问题还是 isolate 边界问题。
  final bool parseInIsolate;

  /// 多书并发解析度（默认 3，充分利用多核手机 CPU 同时避免大书同时入内存导致 OOM）。
  final int concurrency;

  Future<ImportReport> importFrom(
    FileSource source, {
    void Function(int done, int total)? onProgress,
  }) async {
    final files = await source.list();
    if (files.isEmpty) return const ImportReport(<ImportItemResult>[]);

    // 一次性预载已有书库索引，避免每本书重复执行 4 次 SQLite SELECT。
    final existingBooks = await db.select(db.books).get();
    final byIdentity = <String, Book>{};
    final knownHashes = <String>{};
    for (final b in existingBooks) {
      knownHashes.add(b.fileHash);
      final uri = b.fileUri;
      if (uri != null && uri.isNotEmpty) byIdentity[uri] = b;
      byIdentity[b.filePath] = b;
    }

    final results = List<ImportItemResult?>.filled(files.length, null);
    var completed = 0;

    void finish(int index, ImportItemResult item) {
      results[index] = item;
      completed++;
      onProgress?.call(completed, files.length);
    }

    // 第一阶段：O(1) 过滤非 txt 与未变化文件（零磁盘 IO、零 DB 查询）。
    final pendingIndices = <int>[];
    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      if (!file.isTxt) {
        finish(
          i,
          ImportItemResult(
            displayPath: file.displayPath,
            status: ImportStatus.unsupported,
            message: '暂只支持 .txt',
          ),
        );
        continue;
      }
      final existing = byIdentity[file.identity];
      if (existing != null && _isUnchanged(existing, file)) {
        finish(
          i,
          ImportItemResult(
            displayPath: file.displayPath,
            status: ImportStatus.unchanged,
            bookId: existing.canonicalId ?? existing.id,
          ),
        );
        continue;
      }
      pendingIndices.add(i);
    }

    if (pendingIndices.isEmpty) {
      return ImportReport(results.cast<ImportItemResult>());
    }

    // 第二阶段：有界多核并发（读盘 + 零拷贝单 Isolate 哈希/解析并行，SQLite 写事务串行）。
    final workerCount = parseInIsolate
        ? math.min(math.max(1, concurrency), pendingIndices.length)
        : 1;
    var cursor = 0;
    Future<void> dbLock = Future<void>.value();

    Future<T> runDbSerial<T>(Future<T> Function() action) {
      final prev = dbLock;
      final completer = Completer<void>();
      dbLock = completer.future;
      return prev.then((_) => action()).whenComplete(completer.complete);
    }

    Future<void> worker() async {
      while (true) {
        if (cursor >= pendingIndices.length) return;
        final fileIdx = pendingIndices[cursor++];
        final file = files[fileIdx];
        final item = await _processOne(
          source,
          file,
          knownHashes: knownHashes,
          runDbSerial: runDbSerial,
        );
        finish(fileIdx, item);
      }
    }

    await Future.wait([
      for (var w = 0; w < workerCount; w++) worker(),
    ]);

    return ImportReport(results.cast<ImportItemResult>());
  }

  static bool _isUnchanged(Book existing, SourceFile file) {
    if (existing.fileSize != file.sizeBytes) return false;
    final a = existing.sourceModified;
    final b = file.modified;
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    // SQLite 存秒级时间戳，毫秒级细微差异不视为文件变动。
    return (a.millisecondsSinceEpoch - b.millisecondsSinceEpoch).abs() < 1000;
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

  Future<ImportItemResult> _processOne(
    FileSource source,
    SourceFile file, {
    required Set<String> knownHashes,
    required Future<T> Function<T>(Future<T> Function() action) runDbSerial,
  }) async {
    try {
      // 1) 读取字节；空文件直接判失败（AC-07）。
      final bytes = await source.readBytes(file);
      if (bytes.isEmpty) {
        return ImportItemResult(
          displayPath: file.displayPath,
          status: ImportStatus.failed,
          message: '文件为空',
        );
      }

      // 2) 单次零拷贝 Isolate：先算 SHA-256，命中已知哈希直接跳过解析；否则顺手解析全文。
      final hashSnapshot = Set<String>.of(knownHashes);
      final analyzed = parseInIsolate
          ? await _analyzeBytesInIsolate(bytes, hashSnapshot)
          : () {
              final h = FileFingerprint.ofBytes(bytes);
              if (hashSnapshot.contains(h)) {
                return _AnalyzeResult(fileHash: h, parsed: null);
              }
              return _AnalyzeResult(fileHash: h, parsed: parseTxtBytes(bytes));
            }();
      final hash = analyzed.fileHash;
      final parsed = analyzed.parsed;

      // 3) 串行写库：检查同路径更新 / L1 重复 / 事务入库与 L2 疑似重复。
      return await runDbSerial(() async {
        final samePath = await _findByIdentity(file);
        if (samePath != null && samePath.fileHash == hash) {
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
          knownHashes.add(hash);
          return ImportItemResult(
            displayPath: file.displayPath,
            status: ImportStatus.duplicate,
            bookId: canonicalId,
            message: '内容与《${duplicate.title}》完全一致',
          );
        }

        // 兜底：若此前快照误跳过（极罕见竞态），按需补解析。
        final parsedBook = parsed ??
            (parseInIsolate
                ? await parseTxtInIsolate(bytes)
                : parseTxtBytes(bytes));
        if (parsedBook.chapters.isEmpty) {
          return ImportItemResult(
            displayPath: file.displayPath,
            status: ImportStatus.failed,
            message: '未解析出有效正文内容',
          );
        }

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
              contentHash: Value(parsedBook.contentHash),
              fileSize: Value(file.sizeBytes),
              encoding: Value(parsedBook.encodingLabel),
              wordCount: Value(parsedBook.charLength),
              chapterCount: Value(parsedBook.chapters.length),
              canonicalId: const Value(null),
              sourceModified: Value(file.modified),
              indexVersion: const Value(2),
            ));
            await (db.delete(db.chapters)
                  ..where((c) => c.bookId.equals(bookId)))
                .go();
          } else {
            bookId = await db.into(db.books).insert(BooksCompanion.insert(
                  title: meta.title,
                  author: Value(meta.author),
                  filePath: file.displayPath,
                  fileUri: Value(file.uri),
                  fileHash: hash,
                  contentHash: Value(parsedBook.contentHash),
                  fileSize: file.sizeBytes,
                  format: 'txt',
                  encoding: parsedBook.encodingLabel,
                  wordCount: Value(parsedBook.charLength),
                  chapterCount: Value(parsedBook.chapters.length),
                  addedAt: DateTime.now(),
                  sourceModified: Value(file.modified),
                  indexVersion: const Value(2),
                ));
          }
          await _insertChapters(bookId, parsedBook.chapters);

          final near = await _findByContentHash(
            parsedBook.contentHash,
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
        knownHashes.add(hash);

        return ImportItemResult(
          displayPath: file.displayPath,
          status: ImportStatus.added,
          bookId: bookId,
          message: samePath != null
              ? '已更新 · ${parsedBook.note}'
              : parsedBook.note,
        );
      });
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
