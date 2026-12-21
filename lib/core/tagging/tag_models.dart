import '../data/database.dart';
import '../data/vocab_loader.dart';
import '../domain/tag.dart';
import 'secret_store.dart';

/// AI 自动打标配置。
///
/// [apiKey] 必须经由 [SecretStore] 单独加密保存，绝不写入 SQLite `settings` 表，
/// 也不应出现在 [toString] 或任何异常消息中。
class TaggingConfig {
  const TaggingConfig({
    this.apiKey = '',
    this.baseUrl = defaultBaseUrl,
    this.model = defaultModel,
    this.maxConcurrency = defaultConcurrency,
    this.autoTagOnImport = true,
  });

  static const String defaultBaseUrl = 'https://api.deepseek.com';
  static const String defaultModel = 'deepseek-chat';
  static const int defaultConcurrency = 3;
  static const int minConcurrency = 1;
  static const int maxConcurrencyLimit = 5;

  final String apiKey;
  final String baseUrl;
  final String model;
  final int maxConcurrency;
  final bool autoTagOnImport;

  bool get hasApiKey => apiKey.trim().isNotEmpty;

  String get normalizedBaseUrl {
    var trimmed = baseUrl.trim();
    if (trimmed.isEmpty) return defaultBaseUrl;
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed.isEmpty ? defaultBaseUrl : trimmed;
  }

  String get normalizedModel {
    final trimmed = model.trim();
    return trimmed.isEmpty ? defaultModel : trimmed;
  }

  int get clampedConcurrency =>
      maxConcurrency.clamp(minConcurrency, maxConcurrencyLimit);

  /// 构造 `/chat/completions` 接口地址，避免重复拼接后缀。
  Uri chatCompletionsUri() {
    final base = normalizedBaseUrl;
    if (base.toLowerCase().endsWith('/chat/completions')) {
      return Uri.parse(base);
    }
    return Uri.parse('$base/chat/completions');
  }

  TaggingConfig copyWith({
    String? apiKey,
    String? baseUrl,
    String? model,
    int? maxConcurrency,
    bool? autoTagOnImport,
  }) {
    return TaggingConfig(
      apiKey: apiKey ?? this.apiKey,
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      maxConcurrency: maxConcurrency ?? this.maxConcurrency,
      autoTagOnImport: autoTagOnImport ?? this.autoTagOnImport,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TaggingConfig &&
      other.apiKey == apiKey &&
      other.baseUrl == baseUrl &&
      other.model == model &&
      other.maxConcurrency == maxConcurrency &&
      other.autoTagOnImport == autoTagOnImport;

  @override
  int get hashCode =>
      Object.hash(apiKey, baseUrl, model, maxConcurrency, autoTagOnImport);

  @override
  String toString() => 'TaggingConfig('
      'apiKey: ${hasApiKey ? '***' : '(empty)'}, '
      'baseUrl: $normalizedBaseUrl, '
      'model: $normalizedModel, '
      'maxConcurrency: $clampedConcurrency, '
      'autoTagOnImport: $autoTagOnImport)';
}

/// 打标配置读写：非敏感字段存 SQLite `settings`，API Key 独占 [SecretStore]。
class TaggingConfigStore {
  const TaggingConfigStore(this.db, this.secrets);

  static const String keyApiKey = 'tagging.apiKey';
  static const String keyBaseUrl = 'tagging.baseUrl';
  static const String keyModel = 'tagging.model';
  static const String keyMaxConcurrency = 'tagging.maxConcurrency';
  static const String keyAutoTagOnImport = 'tagging.autoTagOnImport';

  final AppDatabase db;
  final SecretStore secrets;

  Future<TaggingConfig> load() async {
    final rows = await (db.select(db.settings)
          ..where((t) => t.key.isIn(const [
                keyBaseUrl,
                keyModel,
                keyMaxConcurrency,
                keyAutoTagOnImport,
              ])))
        .get();
    final map = {for (final r in rows) r.key: r.value};
    final apiKey = (await secrets.read(keyApiKey)) ?? '';
    final parsedConcurrency = int.tryParse(map[keyMaxConcurrency] ?? '');
    final autoTagRaw = map[keyAutoTagOnImport];
    return TaggingConfig(
      apiKey: apiKey.trim(),
      baseUrl: (map[keyBaseUrl]?.trim().isNotEmpty ?? false)
          ? map[keyBaseUrl]!.trim()
          : TaggingConfig.defaultBaseUrl,
      model: (map[keyModel]?.trim().isNotEmpty ?? false)
          ? map[keyModel]!.trim()
          : TaggingConfig.defaultModel,
      maxConcurrency: (parsedConcurrency ?? TaggingConfig.defaultConcurrency)
          .clamp(TaggingConfig.minConcurrency, TaggingConfig.maxConcurrencyLimit),
      autoTagOnImport: autoTagRaw == null ? true : autoTagRaw == 'true',
    );
  }

  Future<TaggingConfig> save(TaggingConfig config) async {
    final cleaned = TaggingConfig(
      apiKey: config.apiKey.trim(),
      baseUrl: config.normalizedBaseUrl,
      model: config.normalizedModel,
      maxConcurrency: config.clampedConcurrency,
      autoTagOnImport: config.autoTagOnImport,
    );
    if (cleaned.hasApiKey) {
      await secrets.write(keyApiKey, cleaned.apiKey);
    } else {
      await secrets.delete(keyApiKey);
    }
    await db.transaction(() async {
      await _put(keyBaseUrl, cleaned.baseUrl);
      await _put(keyModel, cleaned.model);
      await _put(keyMaxConcurrency, cleaned.maxConcurrency.toString());
      await _put(keyAutoTagOnImport, cleaned.autoTagOnImport.toString());
      // 防御性清理：确保 settings 表永远不会残留明文 apiKey。
      await (db.delete(db.settings)..where((t) => t.key.equals(keyApiKey))).go();
    });
    return cleaned;
  }

  Future<void> _put(String key, String value) {
    return db.into(db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        );
  }
}

/// 三段正文采样（开头 / 中段 / 后段）。
class TextSamples {
  const TextSamples({
    required this.head,
    required this.mid,
    required this.tail,
    this.isShort = false,
  });

  final String head;
  final String mid;
  final String tail;
  final bool isShort;

  bool get isEmpty =>
      head.trim().isEmpty && mid.trim().isEmpty && tail.trim().isEmpty;
}

/// 单个结构层标签的特征词密度统计。
class FeatureStat {
  const FeatureStat({
    required this.tag,
    required this.count,
    required this.densityPer10k,
  });

  final String tag;
  final int count;

  /// 每万字命中次数（已扣除停用组合）。
  final double densityPer10k;
}

/// 送入 [TagProvider] 的单本书打标输入。
class TaggingInput {
  const TaggingInput({
    required this.bookId,
    required this.title,
    required this.textLength,
    required this.samples,
    required this.featureStats,
    this.author,
    this.scannedChars = 0,
    this.isFragment = false,
  });

  final int bookId;
  final String title;
  final String? author;
  final int textLength;
  final int scannedChars;
  final TextSamples samples;
  final List<FeatureStat> featureStats;
  final bool isFragment;
}

/// 经受控词表强校验后的单本书打标输出。
class TaggingOutput {
  const TaggingOutput({
    required this.l1,
    required this.genre,
    required this.structure,
    required this.romance,
    required this.freeTags,
    required this.confidence,
    required this.reason,
    required this.vocabVersion,
    this.source = TagSource.llm,
    this.droppedTags = const [],
    this.issues = const [],
    this.needsReview = false,
  });

  final List<String> l1;
  final List<String> genre;
  final List<String> structure;
  final List<String> romance;
  final List<String> freeTags;
  final double confidence;
  final String reason;
  final String vocabVersion;
  final TagSource source;
  final List<String> droppedTags;
  final List<String> issues;
  final bool needsReview;
}

/// 后台 `tag_jobs` 队列进度快照（独立 stream，避免重建阅读页）。
class TagQueueSnapshot {
  const TagQueueSnapshot({
    this.pending = 0,
    this.running = 0,
    this.done = 0,
    this.failed = 0,
    this.isRunning = false,
    this.pausedForAuth = false,
    this.lastError,
    this.currentBookTitle,
  });

  final int pending;
  final int running;
  final int done;
  final int failed;
  final bool isRunning;
  final bool pausedForAuth;
  final String? lastError;

  /// 当前正在打标的书名（用于进度条直观反馈）。
  final String? currentBookTitle;

  int get active => pending + running;
  int get total => pending + running + done + failed;
  int get finished => done + failed;
  bool get hasActivity =>
      pending > 0 || running > 0 || failed > 0 || pausedForAuth;
  double get progress => total == 0 ? 0.0 : finished / total;

  @override
  bool operator ==(Object other) =>
      other is TagQueueSnapshot &&
      other.pending == pending &&
      other.running == running &&
      other.done == done &&
      other.failed == failed &&
      other.isRunning == isRunning &&
      other.pausedForAuth == pausedForAuth &&
      other.lastError == lastError &&
      other.currentBookTitle == currentBookTitle;

  @override
  int get hashCode => Object.hash(
        pending,
        running,
        done,
        failed,
        isRunning,
        pausedForAuth,
        lastError,
        currentBookTitle,
      );
}

/// 打标提供方异常（所有 [message] 均应先经 [sanitizeSecret] 脱敏）。
class TagProviderException implements Exception {
  const TagProviderException(
    this.message, {
    this.statusCode,
    this.retryable = false,
    this.isAuthError = false,
  });

  final String message;
  final int? statusCode;
  final bool retryable;
  final bool isAuthError;

  @override
  String toString() => message;
}

/// 标签提供方抽象接口（v0.2 仅提供 OpenAI 兼容实现，预留后续站点回溯扩展点）。
abstract interface class TagProvider {
  String get id;
  Future<TaggingOutput> tag(TaggingInput input);
}

/// 为指定书籍提取三段采样与特征词统计（平台侧负责懒读大文件字节）。
typedef BookSampleLoader = Future<TaggingInput> Function(
  Book book,
  VocabData vocab,
);

final RegExp _bearerPattern = RegExp(r'Bearer\s+\S+', caseSensitive: false);

/// 从错误消息中脱敏 API Key 与 Bearer 凭据。
String sanitizeSecret(String message, [String? secret]) {
  var out = message.replaceAll(_bearerPattern, 'Bearer ***');
  final trimmed = secret?.trim() ?? '';
  if (trimmed.length >= 4) {
    out = out.replaceAll(trimmed, '***');
  }
  return out;
}
