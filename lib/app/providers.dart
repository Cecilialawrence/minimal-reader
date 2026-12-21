import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/data/book_filter.dart';
import '../core/data/database.dart';
import '../core/data/tag_service.dart';
import '../core/data/vocab_loader.dart';
import '../core/import/file_source.dart';
import '../core/tagging/openai_compatible_tag_provider.dart';
import '../core/tagging/secret_store.dart';
import '../core/tagging/tag_models.dart';
import '../core/tagging/tag_queue_worker.dart';
import '../platform/book_text_loader.dart';
import 'app_theme.dart';

/// 全局数据库实例，由 `main.dart` 的 `ProviderScope` 注入。
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// 平台目录选择器（Android 注入 SAF，其他平台默认 null）。
final directoryPickerProvider = Provider<DirectoryPicker?>((ref) => null);

/// 已解析的冻结受控词表（由 `main.dart` 注入；测试默认空词表）。
final vocabDataProvider = Provider<VocabData>((ref) => VocabData.empty);

/// 敏感配置安全存储（Android 注入 `AndroidSecretStore`；测试默认内存实现）。
final secretStoreProvider = Provider<SecretStore>((ref) => InMemorySecretStore());

/// 书籍采样加载器（测试可注入轻量假实现）。
final bookSampleLoaderProvider = Provider<BookSampleLoader>(
  (ref) => loadBookSampleInput,
);

/// 打标提供方工厂：优先使用已保存的最新内存配置，未加载时回退到存储读取；未配置 Key 返回 null。
final tagProviderFactoryProvider = Provider<TagProviderFactory>((ref) {
  final db = ref.watch(databaseProvider);
  final secrets = ref.watch(secretStoreProvider);
  final vocab = ref.watch(vocabDataProvider);
  return () async {
    final cached = ref.read(taggingConfigProvider).value;
    final config = (cached != null && cached.hasApiKey)
        ? cached
        : await TaggingConfigStore(db, secrets).load();
    if (!config.hasApiKey) return null;
    return OpenAiCompatibleTagProvider(config: config, vocab: vocab);
  };
});

/// AI 打标配置状态（API Key 仅走 `SecretStore`）。
class TaggingConfigNotifier extends AsyncNotifier<TaggingConfig> {
  @override
  Future<TaggingConfig> build() {
    final db = ref.watch(databaseProvider);
    final secrets = ref.watch(secretStoreProvider);
    return TaggingConfigStore(db, secrets).load();
  }

  Future<TaggingConfig> save(TaggingConfig next) async {
    final db = ref.read(databaseProvider);
    final secrets = ref.read(secretStoreProvider);
    final saved = await TaggingConfigStore(db, secrets).save(next);
    state = AsyncData(saved);
    return saved;
  }
}

final taggingConfigProvider =
    AsyncNotifierProvider<TaggingConfigNotifier, TaggingConfig>(
  TaggingConfigNotifier.new,
);

/// 后台打标队列执行器单例（与阅读页完全解耦）。
final tagQueueWorkerProvider = Provider<TagQueueWorker>((ref) {
  final db = ref.watch(databaseProvider);
  final vocab = ref.watch(vocabDataProvider);
  final sampleLoader = ref.watch(bookSampleLoaderProvider);
  final factory = ref.watch(tagProviderFactoryProvider);
  final worker = TagQueueWorker(
    db: db,
    vocab: vocab,
    sampleLoader: sampleLoader,
    providerFactory: factory,
  );
  ref.onDispose(() {
    unawaited(worker.dispose());
  });
  return worker;
});

/// 独立打标进度流：仅进度条与设置页监听，避免后台进度更新触发阅读页重建。
final tagQueueSnapshotProvider = StreamProvider<TagQueueSnapshot>((ref) async* {
  final worker = ref.watch(tagQueueWorkerProvider);
  yield await worker.snapshot();
  yield* worker.snapshots;
});

/// 全局外观主题（纸书 / 护眼 / 深色），持久化在 SQLite `settings` 表。
class AppAppearanceNotifier extends AsyncNotifier<AppAppearance> {
  @override
  Future<AppAppearance> build() {
    final db = ref.watch(databaseProvider);
    return AppAppearanceStore.load(db);
  }

  Future<void> setAppearance(AppAppearance next) async {
    state = AsyncData(next);
    final db = ref.read(databaseProvider);
    await AppAppearanceStore.save(db, next);
  }
}

final appAppearanceProvider =
    AsyncNotifierProvider<AppAppearanceNotifier, AppAppearance>(
  AppAppearanceNotifier.new,
);

/// 书库筛选条件。
class LibraryFilterNotifier extends Notifier<BookFilter> {
  @override
  BookFilter build() => const BookFilter();

  void setFilter(BookFilter next) => state = next;

  void clear() => state = const BookFilter();

  void toggleUncategorized() => state = state.toggleUncategorized();

  void togglePendingReview() => state = state.togglePendingReview();
}

final libraryFilterProvider =
    NotifierProvider<LibraryFilterNotifier, BookFilter>(
  LibraryFilterNotifier.new,
);

/// 书库搜索关键词。
class LibrarySearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query.trim();

  void clear() => state = '';
}

final librarySearchProvider =
    NotifierProvider<LibrarySearchNotifier, String>(
  LibrarySearchNotifier.new,
);

/// 书库列表快照（支持分页加载，突破 300 本硬截断）。
class LibrarySnapshot {
  const LibrarySnapshot({
    this.books = const [],
    this.allTags = const [],
    this.tagNames = const {},
    this.progressByBook = const {},
    this.lastRead,
    this.pendingReviewCount = 0,
    this.hasMore = false,
    this.loadingMore = false,
  });

  final List<Book> books;
  final List<Tag> allTags;
  final Map<int, List<String>> tagNames;
  final Map<int, ReadingProgressEntry> progressByBook;
  final Book? lastRead;
  final int pendingReviewCount;
  final bool hasMore;
  final bool loadingMore;

  LibrarySnapshot copyWith({
    List<Book>? books,
    List<Tag>? allTags,
    Map<int, List<String>>? tagNames,
    Map<int, ReadingProgressEntry>? progressByBook,
    Book? lastRead,
    bool clearLastRead = false,
    int? pendingReviewCount,
    bool? hasMore,
    bool? loadingMore,
  }) {
    return LibrarySnapshot(
      books: books ?? this.books,
      allTags: allTags ?? this.allTags,
      tagNames: tagNames ?? this.tagNames,
      progressByBook: progressByBook ?? this.progressByBook,
      lastRead: clearLastRead ? null : (lastRead ?? this.lastRead),
      pendingReviewCount: pendingReviewCount ?? this.pendingReviewCount,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
    );
  }
}

/// 书库状态控制器：与筛选/搜索解耦，翻页阅读或后台打标不污染无关状态。
class LibraryController extends AsyncNotifier<LibrarySnapshot> {
  static const int pageSize = 100;

  @override
  Future<LibrarySnapshot> build() async {
    final db = ref.watch(databaseProvider);
    final filter = ref.watch(libraryFilterProvider);
    final query = ref.watch(librarySearchProvider);
    return _fetchFirstPage(db, filter, query);
  }

  Future<LibrarySnapshot> _fetchFirstPage(
    AppDatabase db,
    BookFilter filter,
    String query,
  ) async {
    final rows = await BookQueries.books(
      db,
      filter: filter,
      query: query,
      limit: pageSize + 1,
      offset: 0,
    );
    final hasMore = rows.length > pageSize;
    final books = hasMore ? rows.sublist(0, pageSize) : rows;
    final tags = await TagService.allTags(db);
    final tagNames = await TagService.tagNamesByBook(db);
    final progress = await TagService.progressByBook(db);
    final pendingCount = await BookQueries.pendingReviewCount(db);
    final lastRead =
        filter.isEmpty && query.isEmpty ? await BookQueries.lastReadBook(db) : null;
    return LibrarySnapshot(
      books: books,
      allTags: tags,
      tagNames: tagNames,
      progressByBook: progress,
      lastRead: lastRead,
      pendingReviewCount: pendingCount,
      hasMore: hasMore,
    );
  }

  Future<void> refresh() async {
    final db = ref.read(databaseProvider);
    final filter = ref.read(libraryFilterProvider);
    final query = ref.read(librarySearchProvider);
    state = AsyncData(await _fetchFirstPage(db, filter, query));
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    final db = ref.read(databaseProvider);
    final filter = ref.read(libraryFilterProvider);
    final query = ref.read(librarySearchProvider);
    try {
      final rows = await BookQueries.books(
        db,
        filter: filter,
        query: query,
        limit: pageSize + 1,
        offset: current.books.length,
      );
      final hasMore = rows.length > pageSize;
      final extra = hasMore ? rows.sublist(0, pageSize) : rows;
      state = AsyncData(current.copyWith(
        books: [...current.books, ...extra],
        hasMore: hasMore,
        loadingMore: false,
      ));
    } catch (_) {
      state = AsyncData(current.copyWith(loadingMore: false));
    }
  }
}

final libraryControllerProvider =
    AsyncNotifierProvider<LibraryController, LibrarySnapshot>(
  LibraryController.new,
);
