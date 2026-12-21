import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../data/book_filter.dart';
import '../data/database.dart';
import '../data/vocab_loader.dart';
import '../domain/tag.dart';
import 'tag_models.dart';

typedef TagProviderFactory = Future<TagProvider?> Function();

/// 基于 SQLite `tag_jobs` 表的后台打标队列执行器。
///
/// 关键保证：
/// - **并发上限 ≤ 5**（默认 3），通过串行抢锁避免多 worker 重复领取同一任务；
/// - **断点续跑**：启动时调用 [recoverInterrupted] 将上次进程被杀遗留的 `running` 重置为 `pending`；
/// - **合并优先级**：落库严格遵守 `manual > site > llm`，绝不覆盖用户手动标签；
/// - **鉴权保护**：遇到 401/403 立即暂停整个队列，避免把剩余几百本书全部刷成 `failed`；
/// - **失败重试**：瞬时错误累加重试次数，达到 [maxAttempts]（默认 3）进入 `failed`，支持一键重试。
class TagQueueWorker {
  TagQueueWorker({
    required this.db,
    required this.vocab,
    required this.sampleLoader,
    required this.providerFactory,
    this.maxConcurrency = TaggingConfig.defaultConcurrency,
    this.maxAttempts = 3,
    this.onBookTagged,
  });

  final AppDatabase db;
  final VocabData vocab;
  final BookSampleLoader sampleLoader;
  final TagProviderFactory providerFactory;
  final int maxConcurrency;
  final int maxAttempts;
  final void Function(int bookId)? onBookTagged;

  final StreamController<TagQueueSnapshot> _controller =
      StreamController<TagQueueSnapshot>.broadcast();

  bool _running = false;
  bool _stopRequested = false;
  bool _rescanRequested = false;
  bool _pausedForAuth = false;
  bool _disposed = false;
  String? _lastError;
  final Map<int, String> _activeTitles = <int, String>{};
  Future<void>? _activeRun;
  Future<void> _claimChain = Future<void>.value();

  Stream<TagQueueSnapshot> get snapshots => _controller.stream;

  bool get isRunning => _running;

  /// 等待当前活跃批次结束（供测试或退出前收尾使用）。
  Future<void> get idle => _activeRun ?? Future<void>.value();

  /// 启动恢复：把上次异常退出时停在 `running` 的任务重置回 `pending`。
  Future<int> recoverInterrupted() async {
    final count = await (db.update(db.tagJobs)
          ..where((t) => t.status.equals('running')))
        .write(const TagJobsCompanion(status: Value('pending')));
    await _emitSnapshot();
    return count;
  }

  /// 将指定书籍加入打标队列，返回实际新增的任务数。
  ///
  /// - 跳过不存在或去重副记录（`canonicalId != null`）；
  /// - 跳过已有活跃任务（`pending` / `running`）的书；
  /// - 当 [force] 为 false 时，跳过已按当前词表版本打过标、或已有 `manual` 标签的书。
  Future<int> enqueueBooks(List<int> bookIds, {bool force = false}) async {
    if (bookIds.isEmpty) return 0;
    final uniqueIds = <int>{};
    final ordered = <int>[];
    for (final id in bookIds) {
      if (uniqueIds.add(id)) ordered.add(id);
    }

    var inserted = 0;
    final now = DateTime.now();
    await db.transaction(() async {
      // 若当前没有待处理/进行中/失败任务，清理上一批已完成的旧记录，让进度条从 0/N 重新计数。
      final leftover = await (db.select(db.tagJobs)
            ..where((t) => t.status.isIn(const ['pending', 'running', 'failed']))
            ..limit(1))
          .get();
      if (leftover.isEmpty) {
        await (db.delete(db.tagJobs)..where((t) => t.status.equals('done'))).go();
      }

      final activeRows = await (db.selectOnly(db.tagJobs)
            ..addColumns([db.tagJobs.bookId])
            ..where(db.tagJobs.status.isIn(const ['pending', 'running'])))
          .get();
      final activeBookIds = {
        for (final r in activeRows) r.read(db.tagJobs.bookId)!,
      };

      for (final id in ordered) {
        if (activeBookIds.contains(id)) continue;
        final books = await (db.select(db.books)
              ..where((b) => b.id.equals(id) & b.canonicalId.isNull())
              ..limit(1))
            .get();
        if (books.isEmpty) continue;
        final book = books.first;

        if (!force) {
          if (vocab.version != '0' && book.tagVocabVersion == vocab.version) {
            continue;
          }
          final manual = await (db.select(db.bookTags)
                ..where((bt) =>
                    bt.bookId.equals(id) & bt.source.equals(TagSource.manual.name))
                ..limit(1))
              .get();
          if (manual.isNotEmpty) continue;
        }

        await db.into(db.tagJobs).insert(TagJobsCompanion.insert(
              bookId: id,
              status: 'pending',
              createdAt: now,
            ));
        activeBookIds.add(id);
        inserted++;
      }
    });

    if (inserted > 0) {
      await _emitSnapshot();
    }
    return inserted;
  }

  /// 将全部尚未打任何正式标签的主记录入队。
  Future<int> enqueueUntagged() async {
    final ids = await BookQueries.untaggedCanonicalIds(db);
    return enqueueBooks(ids);
  }

  /// 将全部 `failed` 任务重置为 `pending` 并清零重试次数。
  Future<int> retryFailed() async {
    final count = await (db.update(db.tagJobs)
          ..where((t) => t.status.equals('failed')))
        .write(const TagJobsCompanion(
          status: Value('pending'),
          attempts: Value(0),
          lastError: Value(null),
        ));
    _pausedForAuth = false;
    _lastError = null;
    await _emitSnapshot();
    return count;
  }

  /// 启动后台执行；若未配置可用的 [TagProvider] 或初始化异常，会记录提示到快照而非静默卡住。
  Future<void> start() async {
    if (_disposed) return;
    if (_running) {
      _rescanRequested = true;
      return;
    }
    TagProvider? provider;
    try {
      provider = await providerFactory();
    } catch (e) {
      _lastError = sanitizeSecret('初始化打标服务失败：$e');
      await _emitSnapshot();
      return;
    }
    if (provider == null) {
      final snap = await snapshot();
      if (snap.pending > 0) {
        _lastError = '未配置 API Key，无法启动打标队列';
        await _emitSnapshot();
      }
      return;
    }
    if (_disposed) return;

    final current = await snapshot();
    if (current.pending == 0) {
      _pausedForAuth = false;
      await _emitSnapshot();
      return;
    }

    _running = true;
    _stopRequested = false;
    _rescanRequested = false;
    _pausedForAuth = false;
    _lastError = null;
    await _emitSnapshot();

    final completer = Completer<void>();
    _activeRun = completer.future;

    unawaited(() async {
      try {
        while (true) {
          final snap = await snapshot();
          final concurrency = maxConcurrency.clamp(
            TaggingConfig.minConcurrency,
            TaggingConfig.maxConcurrencyLimit,
          );
          final workerCount = math.min(concurrency, snap.pending);
          if (workerCount <= 0 || _stopRequested || _disposed) break;

          await Future.wait([
            for (var i = 0; i < workerCount; i++) _workerLoop(provider!),
          ]);

          if (!_rescanRequested || _stopRequested || _disposed) break;
          _rescanRequested = false;
        }
      } catch (e) {
        _lastError = sanitizeSecret('后台打标异常：$e');
      } finally {
        _activeTitles.clear();
        _running = false;
        _activeRun = null;
        await _emitSnapshot();
        if (!completer.isCompleted) completer.complete();
      }
    }());
  }

  /// 请求停止：不再领取新任务，并等待当前在途请求结束。
  Future<void> stop() async {
    _stopRequested = true;
    _rescanRequested = false;
    await (_activeRun ?? Future<void>.value());
  }

  /// 查询当前队列快照。
  Future<TagQueueSnapshot> snapshot() async {
    if (_disposed) return const TagQueueSnapshot();
    final rows = await db.customSelect(
      'SELECT status, COUNT(*) AS cnt FROM tag_jobs GROUP BY status',
    ).get();
    var pending = 0;
    var running = 0;
    var done = 0;
    var failed = 0;
    for (final row in rows) {
      final status = row.read<String>('status');
      final cnt = row.read<int>('cnt');
      switch (status) {
        case 'pending':
          pending = cnt;
        case 'running':
          running = cnt;
        case 'done':
          done = cnt;
        case 'failed':
          failed = cnt;
      }
    }
    return TagQueueSnapshot(
      pending: pending,
      running: running,
      done: done,
      failed: failed,
      isRunning: _running,
      pausedForAuth: _pausedForAuth,
      lastError: _lastError,
      currentBookTitle:
          _activeTitles.isEmpty ? null : _activeTitles.values.first,
    );
  }

  Future<void> dispose() async {
    _disposed = true;
    _stopRequested = true;
    _rescanRequested = false;
    try {
      await (_activeRun ?? Future<void>.value());
    } catch (_) {
      // 忽略关闭阶段异常
    }
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }

  Future<void> _workerLoop(TagProvider provider) async {
    while (!_stopRequested && !_disposed) {
      final job = await _claimNextJob();
      if (job == null) return;
      await _emitSnapshot();
      await _processJob(provider, job);
      await _emitSnapshot();
    }
  }

  Future<TagJob?> _claimNextJob() {
    final result = Completer<TagJob?>();
    _claimChain = _claimChain.catchError((_) {}).then((_) async {
      if (_stopRequested || _disposed) {
        result.complete(null);
        return;
      }
      try {
        final rows = await (db.select(db.tagJobs)
              ..where((t) => t.status.equals('pending'))
              ..orderBy([(t) => OrderingTerm.asc(t.id)])
              ..limit(1))
            .get();
        if (rows.isEmpty) {
          result.complete(null);
          return;
        }
        final job = rows.first;
        final updated = await (db.update(db.tagJobs)
              ..where((t) => t.id.equals(job.id) & t.status.equals('pending')))
            .write(const TagJobsCompanion(status: Value('running')));
        result.complete(updated > 0 ? job : null);
      } catch (e, st) {
        result.completeError(e, st);
      }
    });
    return result.future;
  }

  Future<void> _processJob(TagProvider provider, TagJob job) async {
    try {
      final books = await (db.select(db.books)
            ..where((b) => b.id.equals(job.bookId) & b.canonicalId.isNull())
            ..limit(1))
          .get();
      if (books.isEmpty) {
        await (db.delete(db.tagJobs)..where((t) => t.id.equals(job.id))).go();
        return;
      }
      final book = books.first;
      _activeTitles[job.id] = book.title;
      await _emitSnapshot();
      final input = await sampleLoader(book, vocab);
      final output = await provider.tag(input);
      if (_disposed) return;
      await _persistResult(book.id, job.id, output);
      onBookTagged?.call(book.id);
    } catch (e) {
      if (_disposed) return;
      await _handleFailure(job, e);
    } finally {
      _activeTitles.remove(job.id);
    }
  }

  Future<void> _persistResult(
    int bookId,
    int jobId,
    TaggingOutput output,
  ) async {
    final now = DateTime.now();
    final incomingRank = _sourceRank(output.source.name);

    await db.transaction(() async {
      final existing = await (db.select(db.bookTags)
            ..where((bt) => bt.bookId.equals(bookId)))
          .get();
      final existingRankByTag = <int, int>{};
      for (final row in existing) {
        final r = _sourceRank(row.source);
        final prev = existingRankByTag[row.tagId] ?? 0;
        if (r > prev) existingRankByTag[row.tagId] = r;
      }

      // 仅清除同来源（如 llm）的旧标签，绝不触碰 manual / site 等更高优先级标签。
      await (db.delete(db.bookTags)
            ..where((bt) =>
                bt.bookId.equals(bookId) & bt.source.equals(output.source.name)))
          .go();

      Future<void> writeLayer(String layer, List<String> names) async {
        for (final name in names) {
          final tagId = await _ensureTagId(name, layer, output.vocabVersion);
          final prevRank = existingRankByTag[tagId] ?? 0;
          if (prevRank > incomingRank) continue;
          await db.into(db.bookTags).insertOnConflictUpdate(
                BookTagsCompanion.insert(
                  bookId: bookId,
                  tagId: tagId,
                  source: output.source.name,
                  confidence: output.confidence,
                  createdAt: now,
                ),
              );
        }
      }

      await writeLayer(TagLayer.l1.name, output.l1);
      await writeLayer(TagLayer.genre.name, output.genre);
      await writeLayer(TagLayer.structure.name, output.structure);
      await writeLayer(TagLayer.romance.name, output.romance);

      await (db.delete(db.freeTags)..where((f) => f.bookId.equals(bookId))).go();
      for (final free in output.freeTags) {
        await db.into(db.freeTags).insert(
              FreeTagsCompanion.insert(bookId: bookId, name: free),
              mode: InsertMode.insertOrIgnore,
            );
      }

      await (db.update(db.books)..where((b) => b.id.equals(bookId))).write(
        BooksCompanion(
          tagConfidence: Value(output.confidence),
          tagReason: Value(output.reason),
          tagVocabVersion: Value(output.vocabVersion),
          tagReviewPending: Value(output.needsReview),
        ),
      );

      await (db.update(db.tagJobs)..where((t) => t.id.equals(jobId))).write(
        const TagJobsCompanion(
          status: Value('done'),
          lastError: Value(null),
        ),
      );
    });
  }

  Future<int> _ensureTagId(String name, String layer, String vocabVersion) async {
    final rows = await (db.select(db.tags)
          ..where((t) => t.name.equals(name) & t.layer.equals(layer))
          ..limit(1))
        .get();
    if (rows.isNotEmpty) return rows.first.id;
    await db.into(db.tags).insert(
          TagsCompanion.insert(
            name: name,
            layer: layer,
            vocabVersion: vocabVersion,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    final created = await (db.select(db.tags)
          ..where((t) => t.name.equals(name) & t.layer.equals(layer))
          ..limit(1))
        .getSingle();
    return created.id;
  }

  Future<void> _handleFailure(TagJob job, Object error) async {
    final nextAttempts = job.attempts + 1;
    final sanitized = sanitizeSecret(error.toString());
    final isAuth = error is TagProviderException && error.isAuthError;
    final nonRetryable = error is TagProviderException && !error.retryable;

    if (isAuth) {
      await (db.update(db.tagJobs)..where((t) => t.id.equals(job.id))).write(
        TagJobsCompanion(
          status: const Value('failed'),
          attempts: Value(nextAttempts),
          lastError: Value(sanitized),
        ),
      );
      _pausedForAuth = true;
      _lastError = sanitized;
      _stopRequested = true;
      return;
    }

    if (nonRetryable || nextAttempts >= maxAttempts) {
      await (db.update(db.tagJobs)..where((t) => t.id.equals(job.id))).write(
        TagJobsCompanion(
          status: const Value('failed'),
          attempts: Value(nextAttempts),
          lastError: Value(sanitized),
        ),
      );
      _lastError = sanitized;
      return;
    }

    await (db.update(db.tagJobs)..where((t) => t.id.equals(job.id))).write(
      TagJobsCompanion(
        status: const Value('pending'),
        attempts: Value(nextAttempts),
        lastError: Value(sanitized),
      ),
    );
    _lastError = sanitized;
  }

  Future<void> _emitSnapshot() async {
    if (_disposed || _controller.isClosed) return;
    try {
      final snap = await snapshot();
      if (!_disposed && !_controller.isClosed) {
        _controller.add(snap);
      }
    } catch (_) {
      // 数据库在测试清理阶段已关闭时静默忽略
    }
  }

  static int _sourceRank(String source) => switch (source) {
        'manual' => 3,
        'site' => 2,
        'llm' => 1,
        _ => 0,
      };
}
