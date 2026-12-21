import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app_theme.dart';
import 'app/providers.dart';
import 'core/data/database.dart';
import 'core/data/tag_seed.dart';
import 'core/data/vocab_loader.dart';
import 'core/import/file_source.dart';
import 'core/tagging/secret_store.dart';
import 'features/library/library_page.dart';
import 'platform/android_saf_source.dart';
import 'platform/database_factory.dart';
import 'platform/secret_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await openAppDatabase();
  var vocab = VocabData.empty;
  try {
    final vocabJson = await rootBundle.loadString('assets/vocab/net-novel.zh.json');
    vocab = VocabLoader.parse(vocabJson);
    await VocabLoader.syncVocabIfNeeded(db, vocab);
  } catch (_) {
    await seedTagsIfEmpty(db);
  }
  final picker = Platform.isAndroid ? const AndroidSafDirectoryPicker() : null;
  final secretStore =
      Platform.isAndroid ? const AndroidSecretStore() : InMemorySecretStore();
  runApp(MinimalReaderApp(
    db: db,
    directoryPicker: picker,
    vocabData: vocab,
    secretStore: secretStore,
    recoverTagJobsOnStart: true,
  ));
}

class MinimalReaderApp extends StatelessWidget {
  const MinimalReaderApp({
    super.key,
    required this.db,
    this.directoryPicker,
    this.vocabData = VocabData.empty,
    this.secretStore,
    this.recoverTagJobsOnStart = false,
  });

  final AppDatabase db;
  final DirectoryPicker? directoryPicker;
  final VocabData vocabData;
  final SecretStore? secretStore;
  final bool recoverTagJobsOnStart;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        directoryPickerProvider.overrideWithValue(directoryPicker),
        vocabDataProvider.overrideWithValue(vocabData),
        if (secretStore != null)
          secretStoreProvider.overrideWithValue(secretStore!),
      ],
      child: _ThemedApp(recoverTagJobsOnStart: recoverTagJobsOnStart),
    );
  }
}

class _ThemedApp extends ConsumerWidget {
  const _ThemedApp({required this.recoverTagJobsOnStart});

  final bool recoverTagJobsOnStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance =
        ref.watch(appAppearanceProvider).value ?? AppAppearance.paper;
    return MaterialApp(
      title: '极简阅读器',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(appearance),
      home: recoverTagJobsOnStart
          ? const _TagRecoveryBootstrap(child: LibraryPage())
          : const LibraryPage(),
    );
  }
}

/// 启动后恢复上次进程中断遗留的 `running` 打标任务；仅在已配置 API Key 时自动续跑。
class _TagRecoveryBootstrap extends ConsumerStatefulWidget {
  const _TagRecoveryBootstrap({required this.child});

  final Widget child;

  @override
  ConsumerState<_TagRecoveryBootstrap> createState() =>
      _TagRecoveryBootstrapState();
}

class _TagRecoveryBootstrapState extends ConsumerState<_TagRecoveryBootstrap> {
  @override
  void initState() {
    super.initState();
    unawaited(_recover());
  }

  Future<void> _recover() async {
    try {
      final worker = ref.read(tagQueueWorkerProvider);
      await worker.recoverInterrupted();
      final config = await ref.read(taggingConfigProvider.future);
      if (!config.hasApiKey) return;
      final snap = await worker.snapshot();
      if (snap.pending > 0) {
        await worker.start();
      }
    } catch (_) {
      // 启动恢复失败不得阻塞阅读与书库打开
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
