import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/data/book_filter.dart';
import '../../core/data/database.dart';
import '../../core/data/tag_service.dart';
import '../library/tag_sheet.dart';

/// 待人工确认队列：集中展示 AI 低置信度（< 0.6）或触发词表校验告警的书籍。
class PendingReviewPage extends ConsumerStatefulWidget {
  const PendingReviewPage({super.key});

  @override
  ConsumerState<PendingReviewPage> createState() => _PendingReviewPageState();
}

class _PendingReviewPageState extends ConsumerState<PendingReviewPage> {
  bool _loading = true;
  List<Book> _books = const [];
  Map<int, List<String>> _tagNames = const {};

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final db = ref.read(databaseProvider);
    final books = await BookQueries.pendingReviewBooks(db);
    final tagNames = await TagService.tagNamesByBook(db);
    if (!mounted) return;
    setState(() {
      _books = books;
      _tagNames = tagNames;
      _loading = false;
    });
  }

  Future<void> _confirm(Book book) async {
    final db = ref.read(databaseProvider);
    await TagService.markReviewConfirmed(db, book.id);
    await _reload();
  }

  Future<void> _editTags(Book book) async {
    final db = ref.read(databaseProvider);
    var changed = false;
    await showTagSheet(
      context,
      db: db,
      book: book,
      onChanged: () => changed = true,
    );
    if (changed && mounted) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('待确认（${_books.length}）')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _books.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 56,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text('已全部确认', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          '目前没有需要复核的低置信度书籍',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _books.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final book = _books[index];
                    final tags = _tagNames[book.id] ?? const <String>[];
                    final confLabel = book.tagConfidence == null
                        ? '未评分'
                        : '置信度 ${(book.tagConfidence! * 100).round()}%';
                    final reason = (book.tagReason ?? '').trim();
                    return Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        book.title,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      Text(
                                        book.author ?? '未知作者',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Chip(
                                  label: Text(confLabel),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ],
                            ),
                            if (reason.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                '依据：$reason',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            if (tags.isEmpty)
                              Text(
                                '当前无有效标签',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              )
                            else
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  for (final t in tags)
                                    Chip(
                                      label: Text(t),
                                      visualDensity: VisualDensity.compact,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                ],
                              ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: () => _editTags(book),
                                  child: const Text('改标'),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.tonal(
                                  onPressed: () => _confirm(book),
                                  child: const Text('确认保留'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
