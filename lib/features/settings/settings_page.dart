import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_theme.dart';
import '../../app/providers.dart';
import '../../core/data/vocab_loader.dart';
import '../../core/domain/tag.dart';
import '../../core/tagging/openai_compatible_tag_provider.dart';
import '../../core/tagging/tag_models.dart';

/// 设置页（F13）：API Key 安全配置、模型参数、打标队列控制与受控词表只读查看。
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key, this.connectionTester});

  /// 测试用：注入连接测试回调，避免 widget 测试触发真实网络请求。
  final Future<void> Function(TaggingConfig config)? connectionTester;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final TextEditingController _apiKeyCtrl = TextEditingController();
  final TextEditingController _baseUrlCtrl = TextEditingController();
  final TextEditingController _modelCtrl = TextEditingController();

  bool _initialized = false;
  bool _obscureKey = true;
  bool _autoTagOnImport = true;
  bool _saving = false;
  bool _testing = false;
  String? _feedback;
  bool _feedbackIsError = false;

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    _baseUrlCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  void _syncFromConfig(TaggingConfig config) {
    if (_initialized) return;
    _initialized = true;
    _apiKeyCtrl.text = config.apiKey;
    _baseUrlCtrl.text = config.baseUrl;
    _modelCtrl.text = config.model;
    _autoTagOnImport = config.autoTagOnImport;
  }

  TaggingConfig _draftConfig() => TaggingConfig(
        apiKey: _apiKeyCtrl.text.trim(),
        baseUrl: _baseUrlCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        autoTagOnImport: _autoTagOnImport,
      );

  Future<void> _save({bool showMessage = true}) async {
    setState(() {
      _saving = true;
      _feedback = null;
    });
    try {
      final saved =
          await ref.read(taggingConfigProvider.notifier).save(_draftConfig());
      if (!mounted) return;
      _apiKeyCtrl.text = saved.apiKey;
      _baseUrlCtrl.text = saved.baseUrl;
      _modelCtrl.text = saved.model;
      _autoTagOnImport = saved.autoTagOnImport;
      if (showMessage) {
        setState(() {
          _feedback = saved.hasApiKey
              ? '配置已保存（API Key 已加密存储在本地）'
              : '配置已保存（未填 API Key，将仅使用手动打标）';
          _feedbackIsError = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _feedback = '保存失败：${sanitizeSecret(e.toString(), _apiKeyCtrl.text)}';
        _feedbackIsError = true;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _clearKey() async {
    _apiKeyCtrl.clear();
    await _save();
  }

  Future<void> _testConnection() async {
    final draft = _draftConfig();
    if (!draft.hasApiKey) {
      setState(() {
        _feedback = '请先填写 API Key 再测试连接';
        _feedbackIsError = true;
      });
      return;
    }
    setState(() {
      _testing = true;
      _feedback = '正在测试连接…';
      _feedbackIsError = false;
    });
    try {
      if (widget.connectionTester != null) {
        await widget.connectionTester!(draft);
      } else {
        final vocab = ref.read(vocabDataProvider);
        final provider =
            OpenAiCompatibleTagProvider(config: draft, vocab: vocab);
        await provider.testConnection();
      }
      if (!mounted) return;
      setState(() {
        _feedback = '连接成功（模型 ${draft.normalizedModel} 可用）';
        _feedbackIsError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _feedback = sanitizeSecret(e.toString(), draft.apiKey);
        _feedbackIsError = true;
      });
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _tagUntagged() async {
    await _save(showMessage: false);
    final config = ref.read(taggingConfigProvider).value;
    if (config == null || !config.hasApiKey) {
      if (mounted) {
        setState(() {
          _feedback = '请先填写并保存 API Key，无 Key 时可直接在书库长按手动打标';
          _feedbackIsError = true;
        });
      }
      return;
    }
    final worker = ref.read(tagQueueWorkerProvider);
    final added = await worker.enqueueUntagged();
    final snap = await worker.snapshot();
    if (added == 0 && snap.pending == 0) {
      if (mounted) {
        setState(() {
          _feedback = '没有需要入队的未归类书籍';
          _feedbackIsError = false;
        });
      }
      return;
    }
    await worker.start();
    if (mounted) {
      setState(() {
        _feedback = added > 0
            ? '已将 $added 本未归类书加入后台打标队列并开始处理'
            : '已开始处理队列中 ${snap.pending} 本待打标书籍';
        _feedbackIsError = false;
      });
    }
  }

  Future<void> _resumePending() async {
    await _save(showMessage: false);
    final config = ref.read(taggingConfigProvider).value;
    if (config == null || !config.hasApiKey) {
      if (mounted) {
        setState(() {
          _feedback = '请先填写并保存 API Key 再开始处理队列';
          _feedbackIsError = true;
        });
      }
      return;
    }
    final worker = ref.read(tagQueueWorkerProvider);
    await worker.start();
    if (mounted) {
      setState(() {
        _feedback = '已开始处理队列中的待打标书籍';
        _feedbackIsError = false;
      });
    }
  }

  Future<void> _retryFailed() async {
    final worker = ref.read(tagQueueWorkerProvider);
    final reset = await worker.retryFailed();
    if (reset == 0) return;
    await worker.start();
    if (mounted) {
      setState(() {
        _feedback = '已重新入队 $reset 个失败任务';
        _feedbackIsError = false;
      });
    }
  }

  Future<void> _stopQueue() async {
    await ref.read(tagQueueWorkerProvider).stop();
    if (mounted) {
      setState(() {
        _feedback = '已请求停止后台打标队列（剩余任务保留为待处理）';
        _feedbackIsError = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final asyncConfig = ref.watch(taggingConfigProvider);
    final vocab = ref.watch(vocabDataProvider);
    final appearance =
        ref.watch(appAppearanceProvider).value ?? AppAppearance.paper;

    asyncConfig.whenData(_syncFromConfig);

    final l1Count = vocab.entriesOfLayer('l1').length;
    final genreCount = vocab.entriesOfLayer('genre').length;
    final structureCount = vocab.entriesOfLayer('structure').length;
    final romanceCount = vocab.entriesOfLayer('romance').length;

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: asyncConfig.isLoading && !_initialized
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('外观主题', style: theme.textTheme.titleSmall),
                            const Spacer(),
                            Text(
                              '极简纸书 · 护眼常驻',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final item in AppAppearance.values)
                              ChoiceChip(
                                avatar: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: item.swatchBg,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: item.swatchAccent,
                                      width: 1.2,
                                    ),
                                  ),
                                ),
                                label: Text(item.label),
                                selected: appearance == item,
                                onSelected: (_) => ref
                                    .read(appAppearanceProvider.notifier)
                                    .setAppearance(item),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI 自动打标', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          '留空 API Key 时所有导入、筛选与阅读功能均可正常使用，仅关闭自动打标。',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _apiKeyCtrl,
                          obscureText: _obscureKey,
                          enableSuggestions: false,
                          autocorrect: false,
                          decoration: InputDecoration(
                            labelText: 'API Key',
                            hintText: 'sk-…（留空则仅手动打标）',
                            helperText:
                                '仅存于本机加密存储（AndroidKeyStore），绝不写入数据库或日志',
                            helperMaxLines: 2,
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              tooltip: _obscureKey ? '显示 Key' : '隐藏 Key',
                              icon: Icon(
                                _obscureKey
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () =>
                                  setState(() => _obscureKey = !_obscureKey),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _baseUrlCtrl,
                          keyboardType: TextInputType.url,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'Base URL（OpenAI 兼容）',
                            hintText: TaggingConfig.defaultBaseUrl,
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _modelCtrl,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: '模型名称',
                            hintText: TaggingConfig.defaultModel,
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('导入后自动后台打标'),
                          subtitle: const Text('仅在已配置 API Key 时生效，导入完成后立即阅读'),
                          value: _autoTagOnImport,
                          onChanged: (v) =>
                              setState(() => _autoTagOnImport = v),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton(
                              onPressed:
                                  (_saving || _testing) ? null : () => _save(),
                              child: Text(_saving ? '保存中…' : '保存配置'),
                            ),
                            OutlinedButton(
                              onPressed: (_saving || _testing)
                                  ? null
                                  : _testConnection,
                              child: Text(_testing ? '测试中…' : '测试连接'),
                            ),
                            if (_apiKeyCtrl.text.trim().isNotEmpty ||
                                (asyncConfig.value?.hasApiKey ?? false))
                              TextButton(
                                onPressed:
                                    (_saving || _testing) ? null : _clearKey,
                                child: const Text('清除 Key'),
                              ),
                          ],
                        ),
                        if (_feedback != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _feedbackIsError
                                  ? theme.colorScheme.errorContainer
                                  : theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _feedback!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: _feedbackIsError
                                    ? theme.colorScheme.onErrorContainer
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('打标队列', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        _QueueControlSection(
                          onTagUntagged: _tagUntagged,
                          onResumePending: _resumePending,
                          onRetryFailed: _retryFailed,
                          onStop: _stopQueue,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: Text('受控词表 v${vocab.version}'),
                    subtitle: Text(
                      '大类 $l1Count / 题材 $genreCount / 结构 $structureCount / '
                      '感情线 $romanceCount（共 ${vocab.entries.length} 项）',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _VocabViewerPage(vocab: vocab),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _QueueControlSection extends ConsumerWidget {
  const _QueueControlSection({
    required this.onTagUntagged,
    required this.onResumePending,
    required this.onRetryFailed,
    required this.onStop,
  });

  final VoidCallback onTagUntagged;
  final VoidCallback onResumePending;
  final VoidCallback onRetryFailed;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final snap = ref.watch(tagQueueSnapshotProvider).value ??
        const TagQueueSnapshot();
    final percent = (snap.progress * 100).round();
    final showProgressBar = snap.total > 0 && (snap.isRunning || snap.hasActivity);
    final indeterminate = snap.isRunning && snap.finished == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '待处理 ${snap.pending} · 进行中 ${snap.running} · '
          '已完成 ${snap.done} · 失败 ${snap.failed}',
          style: theme.textTheme.bodyMedium,
        ),
        if (showProgressBar) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: indeterminate ? null : snap.progress,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            snap.isRunning
                ? '总进度 ${snap.finished}/${snap.total}（$percent%）'
                    '${snap.currentBookTitle != null ? ' · 正在处理《${snap.currentBookTitle}》' : ''}'
                : (snap.pending > 0
                    ? '队列未运行（尚有 ${snap.pending} 本待处理），点击下方按钮继续'
                    : '本批已完成 ${snap.done}/${snap.total}'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
        if (snap.pausedForAuth) ...[
          const SizedBox(height: 6),
          Text(
            '队列已因鉴权错误暂停，请检查 API Key 后点「重试失败项」。',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.error),
          ),
        ] else if ((snap.lastError ?? '').isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            '最近提示：${snap.lastError}',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.error),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonal(
              onPressed: onTagUntagged,
              child: const Text('一键为未归类书打标'),
            ),
            if (snap.pending > 0 && !snap.isRunning)
              FilledButton(
                onPressed: onResumePending,
                child: Text('继续打标（${snap.pending}）'),
              ),
            OutlinedButton(
              onPressed: (snap.failed > 0 || snap.pausedForAuth)
                  ? onRetryFailed
                  : null,
              child: const Text('重试失败项'),
            ),
            OutlinedButton(
              onPressed: snap.isRunning ? onStop : null,
              child: const Text('停止当前队列'),
            ),
          ],
        ),
      ],
    );
  }
}

class _VocabViewerPage extends StatelessWidget {
  const _VocabViewerPage({required this.vocab});

  final VocabData vocab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('受控词表 v${vocab.version}')),
      body: vocab.isEmpty
          ? const Center(child: Text('当前未加载受控词表'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                if (vocab.description.isNotEmpty) ...[
                  Text(vocab.description, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                ],
                Text(
                  '每书上限：大类 ≤ ${vocab.limitFor('l1', 2)} · '
                  '题材 ≤ ${vocab.limitFor('genre', 3)} · '
                  '结构 ≤ ${vocab.limitFor('structure', 3)} · '
                  '感情线 ≤ ${vocab.limitFor('romance', 2)} · '
                  '自由标签 ≤ ${vocab.limitFor('free_tags', 5)}',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 12),
                for (final layer in TagLayer.values)
                  _buildLayerSection(theme, layer),
                if (vocab.deprecated.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ExpansionTile(
                    title: Text('已弃用标签（${vocab.deprecated.length}）'),
                    children: [
                      for (final dep in vocab.deprecated)
                        ListTile(
                          dense: true,
                          title: Text('${dep.code} · ${dep.name}'),
                          subtitle: Text(
                            dep.movedTo == null
                                ? '已移除（无替代）'
                                : '迁移至：${dep.movedTo}',
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildLayerSection(ThemeData theme, TagLayer layer) {
    final items = vocab.entriesOfLayer(layer.name);
    if (items.isEmpty) return const SizedBox.shrink();
    return ExpansionTile(
      initiallyExpanded: layer == TagLayer.l1,
      title: Text('${layer.displayName}（${items.length}）'),
      children: [
        for (final item in items)
          ListTile(
            dense: true,
            title: Text(
              item.code != null ? '${item.code} · ${item.name}' : item.name,
            ),
            subtitle: Text(
              layer == TagLayer.l1
                  ? '下辖：${item.genres.join('、')}'
                  : (item.criteria ?? '—'),
            ),
          ),
      ],
    );
  }
}
