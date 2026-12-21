import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/data/database.dart';
import 'package:minimal_reader/core/data/vocab_loader.dart';
import 'package:minimal_reader/core/tagging/feature_extractor.dart';
import 'package:minimal_reader/core/tagging/openai_compatible_tag_provider.dart';
import 'package:minimal_reader/core/tagging/prompt_builder.dart';
import 'package:minimal_reader/core/tagging/secret_store.dart';
import 'package:minimal_reader/core/tagging/tag_models.dart';
import 'package:minimal_reader/core/tagging/tag_queue_worker.dart';
import 'package:minimal_reader/core/tagging/tag_validator.dart';
import 'package:minimal_reader/platform/book_text_loader.dart';

class _FakeTagProvider implements TagProvider {
  _FakeTagProvider(this.handler);

  final Future<TaggingOutput> Function(TaggingInput input) handler;

  @override
  String get id => 'fake';

  @override
  Future<TaggingOutput> tag(TaggingInput input) => handler(input);
}

void main() {
  late VocabData vocab;

  setUpAll(() async {
    final raw = await File('assets/vocab/net-novel.zh.json').readAsString();
    vocab = VocabLoader.parse(raw);
  });

  group('TextSampler 与 FeatureExtractor', () {
    test('按每万字密度计算而非原始命中次数', () {
      final shortText = '修为提升。' * 2000; // 10,000 字，含 2000 次「修为」
      final longText = '$shortText${'甲' * 90000}'; // 100,000 字，同样 2000 次

      final shortRes = FeatureExtractor.extract(shortText, vocab);
      final longRes = FeatureExtractor.extract(longText, vocab);

      final sUp = shortRes.stats.firstWhere((s) => s.tag == '升级流');
      final lUp = longRes.stats.firstWhere((s) => s.tag == '升级流');
      expect(sUp.count, 2000);
      expect(lUp.count, 2000);
      expect(sUp.densityPer10k, 2000.0);
      expect(lUp.densityPer10k, 200.0);
    });

    test('扣除常见修辞/日常停用组合，保留真实特征词命中', () {
      const noiseOnly = '他体验到了无敌的快感，两人眼神交流，做事一丝不苟，看不起病。';
      final noiseRes = FeatureExtractor.extract(noiseOnly, vocab);
      expect(noiseRes.stats.where((s) => s.tag == '无敌流'), isEmpty);
      expect(noiseRes.stats.where((s) => s.tag == '苟道流'), isEmpty);
      expect(noiseRes.stats.where((s) => s.tag == '扮猪吃虎'), isEmpty);

      const mixed = '无敌的快感过后，主角真正无敌于天下。';
      final mixedRes = FeatureExtractor.extract(mixed, vocab);
      final inv = mixedRes.stats.firstWhere((s) => s.tag == '无敌流');
      expect(inv.count, 1, reason: '「无敌的快感」被扣除，真实「无敌」保留 1 次');
    });

    test('遵守 featureScanMaxChars 扫描上限', () {
      final cappedVocab = VocabData(
        version: '1.4',
        entries: vocab.entries,
        limits: vocab.limits,
        sampling: const VocabSampling(featureScanMaxChars: 100),
        featureWords: const {
          '升级流': ['金丹'],
        },
      );
      final text = '${'甲' * 120}金丹金丹金丹';
      final res = FeatureExtractor.extract(text, cappedVocab);
      expect(res.scannedChars, 100);
      expect(res.stats, isEmpty);
    });

    test('TextSampler 处理短文与长文，并识别疑似章节片段', () {
      const cfg = VocabSampling(headChars: 10, midChars: 5, tailChars: 5);
      final shortSample = TextSampler.sample('一二三四五六七八九', cfg);
      expect(shortSample.isShort, isTrue);
      expect(shortSample.head + shortSample.mid + shortSample.tail, '一二三四五六七八九');

      final longText = List.generate(100, (i) => '${i % 10}').join();
      final longSample = TextSampler.sample(longText, cfg);
      expect(longSample.isShort, isFalse);
      expect(longSample.head.length, 10);
      expect(longSample.mid.length, 5);
      expect(longSample.tail.length, 5);

      expect(TextSampler.isLikelyFragment('青云志 第12章', 50000), isTrue);
      expect(TextSampler.isLikelyFragment('sample_ch03', 50000), isTrue);
      expect(TextSampler.isLikelyFragment('短篇试读', 5000), isTrue);
      expect(TextSampler.isLikelyFragment('青云长篇全本', 300000), isFalse);
    });
  });

  group('PromptBuilder', () {
    test('填充 v1.4 词表与每万字密度，且不会误替换正文中的占位符字面量', () {
      const input = TaggingInput(
        bookId: 1,
        title: '测试书 {{BOOK_TITLE}}',
        author: null,
        textLength: 120000,
        scannedChars: 120000,
        samples: TextSamples(
          head: '开头正文包含 {{SAMPLE_TAIL}} 字面量。',
          mid: '中段正文。',
          tail: '独特的尾段标记_XYZ。',
        ),
        featureStats: [
          FeatureStat(tag: '升级流', count: 60, densityPer10k: 5.0),
        ],
        isFragment: false,
      );
      final prompt = PromptBuilder.build(vocab, input);
      expect(prompt, contains('仙侠修仙'));
      expect(prompt, contains('升级流'));
      expect(prompt, contains('5.00 次/万字'));
      expect(prompt, contains('仅供参考'));
      expect(prompt, contains('武侠流/成人同人/其它'));
      expect(prompt, isNot(contains('武侠流/同人流/其它')));
      expect(prompt, contains('"vocabVersion": "1.4"'));
      // 正文字面量保留原样，未被替换成尾段
      expect(prompt, contains('开头正文包含 {{SAMPLE_TAIL}} 字面量。'));
    });
  });

  group('TagValidator', () {
    test('剥离 markdown 代码块并归一化编号', () {
      const raw = '''
```json
{
  "l1": ["修真仙侠"],
  "genre": ["g02"],
  "structure": ["S01", "s02"],
  "romance": ["R01"],
  "free_tags": ["原创"],
  "confidence": 0.88,
  "reason": "出现筑基突破与系统任务",
  "vocabVersion": "1.4"
}
```''';
      final obj = TagValidator.parseJsonContent(raw);
      final out = TagValidator.validate(obj, vocab);
      expect(out.l1, ['修真仙侠']);
      expect(out.genre, ['仙侠修仙']);
      expect(out.structure, ['升级流', '系统流']);
      expect(out.romance, ['无感情线']);
      expect(out.needsReview, isFalse);
      expect(out.droppedTags, isEmpty);
    });

    test('编号 AG05 映射为「成人同人」，成人向自动跳过 structure/romance 且互斥常规 L1', () {
      final out = TagValidator.validate({
        'l1': ['成人向', '都市现实'],
        'genre': ['AG05'],
        'structure': ['升级流'],
        'romance': ['后宫'],
        'free_tags': [],
        'confidence': 0.85,
        'reason': '测试映射规则',
      }, vocab);
      expect(out.l1, ['成人向']);
      expect(out.genre, ['成人同人']);
      expect(out.structure, isEmpty);
      expect(out.romance, isEmpty);
      expect(out.needsReview, isTrue, reason: '混选了互斥常规 L1 应触发复核');
    });

    test('丢弃词表外标签并标记待确认（AC-11）', () {
      final out = TagValidator.validate({
        'l1': ['修真仙侠'],
        'genre': ['仙侠修仙', '不存在的造词'],
        'structure': [],
        'romance': [],
        'free_tags': [],
        'confidence': 0.9,
        'reason': '依据充分',
      }, vocab);
      expect(out.genre, ['仙侠修仙']);
      expect(out.droppedTags, ['genre:不存在的造词']);
      expect(out.needsReview, isTrue);
    });

    test('移除不属于已选 L1 的题材与无 L1 的孤立题材并标记待确认', () {
      final mismatch = TagValidator.validate({
        'l1': ['修真仙侠'],
        'genre': ['仙侠修仙', '科幻'],
        'confidence': 0.9,
        'reason': '跨类混选',
      }, vocab);
      expect(mismatch.genre, ['仙侠修仙']);
      expect(mismatch.needsReview, isTrue);

      final orphan = TagValidator.validate({
        'l1': <String>[],
        'genre': ['科幻'],
        'confidence': 0.9,
        'reason': '缺大类',
      }, vocab);
      expect(orphan.genre, isEmpty);
      expect(orphan.needsReview, isTrue);
    });

    test('感情线互斥按首选保留并标记待确认', () {
      final a = TagValidator.validate({
        'l1': ['玄幻'],
        'genre': ['玄幻'],
        'romance': ['无感情线', '单女主'],
        'confidence': 0.8,
        'reason': '测试',
      }, vocab);
      expect(a.romance, ['无感情线']);
      expect(a.needsReview, isTrue);

      final b = TagValidator.validate({
        'l1': ['玄幻'],
        'genre': ['玄幻'],
        'romance': ['多女主', '单女主'],
        'confidence': 0.8,
        'reason': '测试',
      }, vocab);
      expect(b.romance, ['多女主']);
      expect(b.needsReview, isTrue);
    });

    test('置信度钳制与 0.6 阈值边界、每层数量截断与去重', () {
      final low = TagValidator.validate({
        'l1': ['玄幻', '修真仙侠', '都市现实'],
        'genre': ['玄幻', '玄幻', '克苏鲁诡异', '仙侠修仙', '武侠'],
        'free_tags': ['A', 'A', 'B', 'C', 'D', 'E', 'F'],
        'confidence': 0.59,
        'reason': '边界低分',
      }, vocab);
      expect(low.l1, hasLength(2));
      expect(low.genre, hasLength(3));
      expect(low.freeTags, ['A', 'B', 'C', 'D', 'E']);
      expect(low.needsReview, isTrue);

      final high = TagValidator.validate({
        'l1': ['玄幻'],
        'genre': ['玄幻'],
        'confidence': 1.8,
        'reason': '高分',
      }, vocab);
      expect(high.confidence, 1.0);
      expect(high.needsReview, isFalse);

      final bad = TagValidator.validate({
        'l1': ['玄幻'],
        'genre': ['玄幻'],
        'confidence': 'not-a-number',
        'reason': '坏置信度',
      }, vocab);
      expect(bad.confidence, 0.0);
      expect(bad.needsReview, isTrue);
    });
  });

  group('TaggingConfigStore 与安全存储', () {
    test('API Key 仅写入 SecretStore，绝不落盘到 SQLite settings 表，toString 脱敏', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final secrets = InMemorySecretStore();
      final store = TaggingConfigStore(db, secrets);

      // 预埋一条历史误写行，保存时应自动清除
      await db.into(db.settings).insert(SettingsCompanion.insert(
            key: TaggingConfigStore.keyApiKey,
            value: 'stale-plaintext',
          ));

      final saved = await store.save(const TaggingConfig(
        apiKey: 'sk-super-secret-123456',
        baseUrl: 'https://api.example.com/v1/',
        model: 'deepseek-chat',
        autoTagOnImport: false,
      ));
      expect(saved.baseUrl, 'https://api.example.com/v1');
      expect(saved.toString(), isNot(contains('sk-super-secret')));

      expect(await secrets.read(TaggingConfigStore.keyApiKey), 'sk-super-secret-123456');
      final sqlRows = await db.select(db.settings).get();
      expect(sqlRows.where((r) => r.key == TaggingConfigStore.keyApiKey), isEmpty);
      expect(sqlRows.any((r) => r.value.contains('sk-super-secret')), isFalse);

      final loaded = await store.load();
      expect(loaded.apiKey, 'sk-super-secret-123456');
      expect(loaded.autoTagOnImport, isFalse);
      expect(loaded.chatCompletionsUri().toString(),
          'https://api.example.com/v1/chat/completions');
    });
  });

  group('OpenAiCompatibleTagProvider', () {
    const sampleInput = TaggingInput(
      bookId: 1,
      title: '山海记',
      textLength: 50000,
      samples: TextSamples(head: '开头', mid: '中段', tail: '尾段'),
      featureStats: [],
    );

    test('429 两次后按退避重试并在第 3 次 200 成功', () async {
      var calls = 0;
      final recordedDelays = <Duration>[];
      final provider = OpenAiCompatibleTagProvider(
        config: const TaggingConfig(apiKey: 'sk-test-key-999'),
        vocab: vocab,
        delay: (d) async => recordedDelays.add(d),
        httpPost: (uri, headers, body, timeout) async {
          calls++;
          expect(uri.toString(), 'https://api.deepseek.com/chat/completions');
          expect(headers['Authorization'], 'Bearer sk-test-key-999');
          if (calls < 3) {
            return const HttpJsonResponse(statusCode: 429, body: 'rate limit');
          }
          return HttpJsonResponse(
            statusCode: 200,
            body: json.encode({
              'choices': [
                {
                  'message': {
                    'content': json.encode({
                      'l1': ['修真仙侠'],
                      'genre': ['神话洪荒'],
                      'structure': [],
                      'romance': ['无感情线'],
                      'free_tags': ['山海经'],
                      'confidence': 0.85,
                      'reason': '书名与正文均属神话体系',
                      'vocabVersion': '1.4',
                    }),
                  },
                },
              ],
            }),
          );
        },
      );

      final out = await provider.tag(sampleInput);
      expect(calls, 3);
      expect(recordedDelays, const [Duration(seconds: 1), Duration(seconds: 2)]);
      expect(out.genre, ['神话洪荒']);
      expect(out.freeTags, ['山海经']);
    });

    test('401 绝不重试且异常消息脱敏 API Key 与 Bearer', () async {
      var calls = 0;
      const secret = 'sk-do-not-leak-8888';
      final provider = OpenAiCompatibleTagProvider(
        config: const TaggingConfig(apiKey: secret),
        vocab: vocab,
        delay: (_) async {},
        httpPost: (uri, headers, body, timeout) async {
          calls++;
          return const HttpJsonResponse(
            statusCode: 401,
            body: '{"error":{"message":"Invalid token Bearer sk-do-not-leak-8888"}}',
          );
        },
      );

      await expectLater(
        () => provider.tag(sampleInput),
        throwsA(
          isA<TagProviderException>()
              .having((e) => e.isAuthError, 'isAuthError', isTrue)
              .having((e) => e.retryable, 'retryable', isFalse)
              .having((e) => e.message.contains(secret), 'contains secret', isFalse),
        ),
      );
      expect(calls, 1, reason: '401 鉴权失败不得重试');
    });
  });

  group('TagQueueWorker', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase.memory();
      await VocabLoader.syncVocabIfNeeded(db, vocab);
    });

    tearDown(() => db.close());

    Future<int> addBook(String title, {int? canonicalId}) =>
        db.into(db.books).insert(BooksCompanion.insert(
              title: title,
              filePath: '/books/$title.txt',
              fileHash: 'hash-$title',
              fileSize: 1000,
              format: 'txt',
              encoding: 'utf-8',
              canonicalId: Value(canonicalId),
              addedAt: DateTime(2026, 12, 17),
            ));

    Future<TaggingInput> fakeLoader(Book book, VocabData v) async => TaggingInput(
          bookId: book.id,
          title: book.title,
          textLength: 50000,
          samples: const TextSamples(head: 'a', mid: 'b', tail: 'c'),
          featureStats: const [],
        );

    TaggingOutput okOutput({
      List<String> l1 = const ['修真仙侠'],
      List<String> genre = const ['仙侠修仙'],
      double confidence = 0.85,
      bool needsReview = false,
      String reason = '依据充分',
    }) =>
        TaggingOutput(
          l1: l1,
          genre: genre,
          structure: const ['升级流'],
          romance: const ['无感情线'],
          freeTags: const ['原创'],
          confidence: confidence,
          reason: reason,
          vocabVersion: '1.4',
          needsReview: needsReview,
        );

    test('并发严格受限于 maxConcurrency=3，且跳过重复副记录', () async {
      final ids = [for (var i = 0; i < 8; i++) await addBook('书$i')];
      final shadowId = await addBook('书0副本', canonicalId: ids.first);

      var inFlight = 0;
      var peak = 0;
      final worker = TagQueueWorker(
        db: db,
        vocab: vocab,
        sampleLoader: fakeLoader,
        maxConcurrency: 3,
        providerFactory: () async => _FakeTagProvider((input) async {
          inFlight++;
          if (inFlight > peak) peak = inFlight;
          await Future<void>.delayed(const Duration(milliseconds: 15));
          inFlight--;
          return okOutput();
        }),
      );
      addTearDown(worker.dispose);

      final enqueued = await worker.enqueueBooks([...ids, shadowId]);
      expect(enqueued, 8, reason: '去重副记录不得入队');

      await worker.start();
      await worker.idle;

      expect(peak, 3);
      final snap = await worker.snapshot();
      expect(snap.done, 8);
      expect(snap.failed, 0);
      expect(snap.pending, 0);
    });

    test('recoverInterrupted 恢复遗留 running 任务，低置信度写入 tagReviewPending', () async {
      final id = await addBook('断点书');
      await db.into(db.tagJobs).insert(TagJobsCompanion.insert(
            bookId: id,
            status: 'running',
            createdAt: DateTime(2026, 12, 17),
          ));

      final worker = TagQueueWorker(
        db: db,
        vocab: vocab,
        sampleLoader: fakeLoader,
        providerFactory: () async => _FakeTagProvider(
          (_) async => okOutput(
            confidence: 0.42,
            needsReview: true,
            reason: '线索较少',
          ),
        ),
      );
      addTearDown(worker.dispose);

      expect(await worker.recoverInterrupted(), 1);
      await worker.start();
      await worker.idle;

      final book =
          await (db.select(db.books)..where((b) => b.id.equals(id))).getSingle();
      expect(book.tagConfidence, 0.42);
      expect(book.tagReason, '线索较少');
      expect(book.tagVocabVersion, '1.4');
      expect(book.tagReviewPending, isTrue);
    });

    test('合并优先级 manual > site > llm：force 重跑绝不覆盖 manual/site，仅替换旧 llm', () async {
      final id = await addBook('优先书');
      final tags = await db.select(db.tags).get();
      int tagId(String name, String layer) =>
          tags.singleWhere((t) => t.name == name && t.layer == layer).id;

      // 预置 manual(仙侠修仙)、manual(都市)、site(升级流)、旧 llm(系统流)
      await db.into(db.bookTags).insert(BookTagsCompanion.insert(
            bookId: id,
            tagId: tagId('仙侠修仙', 'genre'),
            source: 'manual',
            confidence: 1.0,
            createdAt: DateTime(2026, 1, 1),
          ));
      await db.into(db.bookTags).insert(BookTagsCompanion.insert(
            bookId: id,
            tagId: tagId('都市', 'genre'),
            source: 'manual',
            confidence: 1.0,
            createdAt: DateTime(2026, 1, 1),
          ));
      await db.into(db.bookTags).insert(BookTagsCompanion.insert(
            bookId: id,
            tagId: tagId('升级流', 'structure'),
            source: 'site',
            confidence: 0.95,
            createdAt: DateTime(2026, 1, 1),
          ));
      await db.into(db.bookTags).insert(BookTagsCompanion.insert(
            bookId: id,
            tagId: tagId('系统流', 'structure'),
            source: 'llm',
            confidence: 0.7,
            createdAt: DateTime(2026, 1, 1),
          ));

      final worker = TagQueueWorker(
        db: db,
        vocab: vocab,
        sampleLoader: fakeLoader,
        providerFactory: () async => _FakeTagProvider((_) async => okOutput()),
      );
      addTearDown(worker.dispose);

      // 非 force 应跳过已有 manual 标签的书
      expect(await worker.enqueueBooks([id]), 0);
      // force 入队后运行
      expect(await worker.enqueueBooks([id], force: true), 1);
      await worker.start();
      await worker.idle;

      final rows = await (db.select(db.bookTags)
            ..where((bt) => bt.bookId.equals(id)))
          .get();
      final byId = {for (final r in rows) r.tagId: r};

      expect(byId[tagId('仙侠修仙', 'genre')]?.source, 'manual');
      expect(byId[tagId('都市', 'genre')]?.source, 'manual');
      expect(byId[tagId('升级流', 'structure')]?.source, 'site');
      expect(byId[tagId('系统流', 'structure')], isNull, reason: '旧 llm 标签应被替换');
      expect(byId[tagId('无感情线', 'romance')]?.source, 'llm');
      expect(byId[tagId('修真仙侠', 'l1')]?.source, 'llm');
    });

    test('瞬时失败满 3 次进入 failed，retryFailed 后可恢复成功', () async {
      final id = await addBook('重试书');
      var shouldFail = true;
      var attemptsSeen = 0;

      final worker = TagQueueWorker(
        db: db,
        vocab: vocab,
        sampleLoader: fakeLoader,
        maxAttempts: 3,
        providerFactory: () async => _FakeTagProvider((_) async {
          attemptsSeen++;
          if (shouldFail) {
            throw const TagProviderException('临时超时', retryable: true);
          }
          return okOutput();
        }),
      );
      addTearDown(worker.dispose);

      await worker.enqueueBooks([id]);
      await worker.start();
      await worker.idle;

      expect(attemptsSeen, 3);
      var snap = await worker.snapshot();
      expect(snap.failed, 1);
      expect(snap.pending, 0);

      shouldFail = false;
      expect(await worker.retryFailed(), 1);
      await worker.start();
      await worker.idle;

      snap = await worker.snapshot();
      expect(snap.done, 1);
      expect(snap.failed, 0);
    });

    test('遇到 401 立即暂停队列，不把剩余待处理书全部刷成 failed', () async {
      final ids = [for (var i = 0; i < 4; i++) await addBook('鉴权书$i')];
      var calls = 0;
      final worker = TagQueueWorker(
        db: db,
        vocab: vocab,
        sampleLoader: fakeLoader,
        maxConcurrency: 1,
        providerFactory: () async => _FakeTagProvider((_) async {
          calls++;
          throw const TagProviderException(
            'API Key 无效',
            statusCode: 401,
            isAuthError: true,
            retryable: false,
          );
        }),
      );
      addTearDown(worker.dispose);

      await worker.enqueueBooks(ids);
      await worker.start();
      await worker.idle;

      expect(calls, 1);
      final snap = await worker.snapshot();
      expect(snap.pausedForAuth, isTrue);
      expect(snap.failed, 1);
      expect(snap.pending, 3);
    });

    test('未配置 API Key 时启动待处理队列会给出 lastError 提示而非静默无反馈', () async {
      final id = await addBook('无Key书');
      final worker = TagQueueWorker(
        db: db,
        vocab: vocab,
        sampleLoader: fakeLoader,
        providerFactory: () async => null,
      );
      addTearDown(worker.dispose);

      await worker.enqueueBooks([id]);
      await worker.start();

      final snap = await worker.snapshot();
      expect(snap.pending, 1);
      expect(snap.isRunning, isFalse);
      expect(snap.lastError, contains('未配置 API Key'));
    });
  });

  group('loadBookSampleInput 大文件懒采样', () {
    test('超过 1MB 的本地文件按三段区间读取并正常统计特征词', () async {
      final dir = await Directory.systemTemp.createTemp('mr_sample_test_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/big.txt');
      // 约 1.2 MB ASCII + 中文
      final content = '修为突破境界提升。${'a' * 1200000}结尾修为。';
      await file.writeAsBytes(utf8.encode(content));
      final stat = await file.stat();

      final book = Book(
        id: 1,
        title: '大书测试',
        author: '作者',
        filePath: file.path,
        fileHash: 'h',
        fileSize: stat.size,
        format: 'txt',
        encoding: 'utf-8',
        wordCount: content.length,
        chapterCount: 1,
        addedAt: DateTime(2026, 12, 17),
        indexVersion: 2,
        tagReviewPending: false,
      );

      final input = await loadBookSampleInput(book, vocab);
      expect(input.samples.head, startsWith('修为突破'));
      expect(input.samples.head.length, vocab.sampling.headChars);
      expect(input.samples.mid.length, vocab.sampling.midChars);
      expect(input.samples.tail.length, vocab.sampling.tailChars);
      expect(input.featureStats.any((s) => s.tag == '升级流'), isTrue);
    });
  });
}
