import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minimal_reader/app/app_theme.dart';
import 'package:minimal_reader/app/providers.dart';
import 'package:minimal_reader/core/data/database.dart';
import 'package:minimal_reader/core/data/vocab_loader.dart';
import 'package:minimal_reader/core/tagging/secret_store.dart';
import 'package:minimal_reader/core/tagging/tag_models.dart';
import 'package:minimal_reader/features/library/library_page.dart';
import 'package:minimal_reader/features/settings/settings_page.dart';
import 'package:minimal_reader/features/tagging/pending_review_page.dart';

void main() {
  late VocabData vocab;
  late AppDatabase db;
  late InMemorySecretStore secrets;

  setUpAll(() async {
    final raw = await File('assets/vocab/net-novel.zh.json').readAsString();
    vocab = VocabLoader.parse(raw);
  });

  setUp(() async {
    db = AppDatabase.memory();
    secrets = InMemorySecretStore();
    await VocabLoader.syncVocabIfNeeded(db, vocab);
  });

  tearDown(() => db.close());

  Future<int> addBook(
    String title, {
    bool pending = false,
    double? confidence,
    String? reason,
  }) =>
      db.into(db.books).insert(BooksCompanion.insert(
            title: title,
            filePath: '/books/$title.txt',
            fileHash: 'h-$title',
            fileSize: 100,
            format: 'txt',
            encoding: 'utf-8',
            tagReviewPending: Value(pending),
            tagConfidence: Value(confidence),
            tagReason: Value(reason),
            addedAt: DateTime(2026, 12, 17),
          ));

  testWidgets('SettingsPage 将 API Key 存入 SecretStore 而非 SQLite，并可查看 v1.4 词表',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        secretStoreProvider.overrideWithValue(secrets),
        vocabDataProvider.overrideWithValue(vocab),
      ],
      child: MaterialApp(
        home: SettingsPage(connectionTester: (_) async {}),
      ),
    ));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'sk-widget-secret-42');
    await tester.enterText(fields.at(1), 'https://api.deepseek.com');
    await tester.enterText(fields.at(2), 'deepseek-chat');
    await tester.tap(find.text('保存配置'));
    await tester.pumpAndSettle();

    expect(
      await secrets.read(TaggingConfigStore.keyApiKey),
      'sk-widget-secret-42',
    );
    final sqlRows = await db.select(db.settings).get();
    expect(sqlRows.any((r) => r.key == TaggingConfigStore.keyApiKey), isFalse);
    expect(find.textContaining('已加密存储'), findsOneWidget);

    // 测试连接
    await tester.tap(find.text('测试连接'));
    await tester.pumpAndSettle();
    expect(find.textContaining('连接成功'), findsOneWidget);

    // 滚动并打开只读受控词表 v1.5
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('受控词表 v1.5'));
    await tester.pumpAndSettle();
    expect(find.textContaining('每书上限'), findsOneWidget);
    expect(find.text('修真仙侠'), findsOneWidget);
  });

  testWidgets('PendingReviewPage 展示 AI 依据与置信度，点「确认保留」后移除', (tester) async {
    final id = await addBook(
      '迷雾试读',
      pending: true,
      confidence: 0.45,
      reason: '采样较短，暂归待确认',
    );
    final tag = (await db.select(db.tags).get())
        .firstWhere((t) => t.name == '玄幻' && t.layer == 'genre');
    await db.into(db.bookTags).insert(BookTagsCompanion.insert(
          bookId: id,
          tagId: tag.id,
          source: 'llm',
          confidence: 0.45,
          createdAt: DateTime(2026, 12, 17),
        ));

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        secretStoreProvider.overrideWithValue(secrets),
        vocabDataProvider.overrideWithValue(vocab),
      ],
      child: const MaterialApp(home: PendingReviewPage()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('迷雾试读'), findsOneWidget);
    expect(find.text('置信度 45%'), findsOneWidget);
    expect(find.textContaining('采样较短'), findsOneWidget);
    expect(find.text('玄幻'), findsOneWidget);

    await tester.tap(find.text('确认保留'));
    await tester.pumpAndSettle();

    expect(find.text('已全部确认'), findsOneWidget);
    final updated =
        await (db.select(db.books)..where((b) => b.id.equals(id))).getSingle();
    expect(updated.tagReviewPending, isFalse);
  });

  testWidgets('LibraryPage 展示队列进度条、待确认入口及筛选，TagSheet 显示 AI 依据',
      (tester) async {
    final id = await addBook(
      '青云录',
      pending: true,
      confidence: 0.52,
      reason: '出现修真门派与炼气',
    );
    await addBook('普通书');
    await db.into(db.tagJobs).insert(TagJobsCompanion.insert(
          bookId: id,
          status: 'pending',
          createdAt: DateTime(2026, 12, 17),
        ));

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        secretStoreProvider.overrideWithValue(secrets),
        vocabDataProvider.overrideWithValue(vocab),
      ],
      child: const MaterialApp(home: LibraryPage()),
    ));
    await tester.pumpAndSettle();

    // 进度条可见
    expect(find.textContaining('后台打标 0/1'), findsOneWidget);
    // 待确认快捷入口可见
    expect(find.widgetWithText(ActionChip, '待确认 1'), findsOneWidget);

    // 筛选面板支持「仅看待确认」
    await tester.tap(find.widgetWithText(ActionChip, '筛选'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('仅看待确认'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('应用'));
    await tester.pumpAndSettle();

    expect(find.text('青云录'), findsOneWidget);
    expect(find.text('普通书'), findsNothing);

    // 长按打开 TagSheet 可看到 AI 依据并确认保留
    await tester.longPress(find.text('青云录'));
    await tester.pumpAndSettle();
    expect(find.textContaining('出现修真门派与炼气'), findsOneWidget);
    await tester.tap(find.text('确认保留'));
    await tester.pumpAndSettle();

    final book =
        await (db.select(db.books)..where((b) => b.id.equals(id))).getSingle();
    expect(book.tagReviewPending, isFalse);
  });

  testWidgets('SettingsPage 存在已有待处理任务时显示进度条与继续按钮，点击可启动并完成打标',
      (tester) async {
    final id = await addBook('待打标测试书');
    await db.into(db.tagJobs).insert(TagJobsCompanion.insert(
          bookId: id,
          status: 'pending',
          createdAt: DateTime(2026, 12, 17),
        ));
    await secrets.write(TaggingConfigStore.keyApiKey, 'sk-fake-key-123');

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        secretStoreProvider.overrideWithValue(secrets),
        vocabDataProvider.overrideWithValue(vocab),
        bookSampleLoaderProvider.overrideWithValue(
          (book, v) async => TaggingInput(
            bookId: book.id,
            title: book.title,
            textLength: 50000,
            samples: const TextSamples(head: '修仙', mid: '筑基', tail: '金丹'),
            featureStats: const [],
          ),
        ),
        tagProviderFactoryProvider.overrideWithValue(
          () async => _FakeProvider(),
        ),
      ],
      child: const MaterialApp(home: SettingsPage()),
    ));
    await tester.pumpAndSettle();

    // 滚动到队列区，应显示进度条与「继续打标（1）」
    await tester.drag(find.byType(ListView), const Offset(0, -550));
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('继续打标（1）'), findsOneWidget);

    // 即使点击「一键为未归类书打标」（added==0），也应启动已有待处理任务并完成
    await tester.tap(find.text('一键为未归类书打标'));
    await tester.pumpAndSettle();

    expect(find.textContaining('已完成 1'), findsOneWidget);
    final updated =
        await (db.select(db.books)..where((b) => b.id.equals(id))).getSingle();
    expect(updated.tagVocabVersion, '1.5');
  });

  testWidgets('SettingsPage 支持切换全局「护眼」外观主题并持久化到数据库', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        secretStoreProvider.overrideWithValue(secrets),
        vocabDataProvider.overrideWithValue(vocab),
      ],
      child: const MaterialApp(home: SettingsPage()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('外观主题'), findsOneWidget);
    await tester.tap(find.text('护眼'));
    await tester.pumpAndSettle();

    expect(await AppAppearanceStore.load(db), AppAppearance.eyecare);
  });
}

class _FakeProvider implements TagProvider {
  @override
  String get id => 'fake-widget';

  @override
  Future<TaggingOutput> tag(TaggingInput input) async => const TaggingOutput(
        l1: ['修真仙侠'],
        genre: ['仙侠修仙'],
        structure: ['升级流'],
        romance: ['无感情线'],
        freeTags: [],
        confidence: 0.9,
        reason: '测试打标成功',
        vocabVersion: '1.5',
      );
}
