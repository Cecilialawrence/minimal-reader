import 'package:material_ui/material_ui.dart';

import '../../core/data/book_service.dart';
import '../../core/data/database.dart';
import '../../core/data/tag_service.dart';
import '../../core/domain/tag.dart';

/// 手动打标面板：长按书打开。
///
/// 按层级分组展示已有标签；没有的用输入框新建后立刻打上。
/// 每次点选都立即写库，关掉面板不会丢标签。
Future<void> showTagSheet(
  BuildContext context, {
  required AppDatabase db,
  required Book book,
  required VoidCallback onChanged,
}) async {
  final tags = await TagService.allTags(db);
  final selected = await TagService.tagIdsOf(db, book.id);
  if (!context.mounted) return;

  final controller = TextEditingController();
  try {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final current = <int>{...selected};
        final all = [...tags];
        var reviewPending = book.tagReviewPending;
        final aiReason = (book.tagReason ?? '').trim();
        final hasAiInfo = aiReason.isNotEmpty ||
            book.tagConfidence != null ||
            reviewPending;
        return StatefulBuilder(
          builder: (builderContext, setSheetState) {
            final theme = Theme.of(builderContext);
            final grouped = <TagLayer, List<Tag>>{};
            for (final tag in all) {
              grouped.putIfAbsent(TagLayer.fromName(tag.layer), () => []).add(tag);
            }
            return SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(builderContext).height * 0.82,
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(builderContext).bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 12, 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 36,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.outline,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '给《${book.title}》打标',
                                        style: theme.textTheme.titleMedium,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '点标签选中或取消，改动会立即保存',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    foregroundColor: theme.colorScheme.error,
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: () async {
                                    final ok = await showDialog<bool>(
                                      context: sheetContext,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('移出书库'),
                                        content: Text(
                                          '从书库中移除《${book.title}》？\n只删除书库记录，不会删除源文件。',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: const Text('取消'),
                                          ),
                                          FilledButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: const Text('移出'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (ok != true) return;
                                    await BookService.removeFromLibrary(
                                      db,
                                      book.id,
                                    );
                                    if (sheetContext.mounted) {
                                      Navigator.of(sheetContext).pop();
                                    }
                                    onChanged();
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                  ),
                                  label: const Text('移出书库'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hasAiInfo) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme.surfaceContainerHighest
                                        .withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'AI 打标'
                                              '${book.tagConfidence != null ? ' · 置信度 ${(book.tagConfidence! * 100).round()}%' : ''}'
                                              '${reviewPending ? ' · 待确认' : ''}',
                                              style: theme
                                                  .textTheme.labelMedium
                                                  ?.copyWith(
                                                color: reviewPending
                                                    ? theme.colorScheme.error
                                                    : theme
                                                        .colorScheme.secondary,
                                              ),
                                            ),
                                          ),
                                          if (reviewPending)
                                            TextButton(
                                              style: TextButton.styleFrom(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                ),
                                                minimumSize: Size.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                              ),
                                              onPressed: () async {
                                                await TagService
                                                    .markReviewConfirmed(
                                                  db,
                                                  book.id,
                                                );
                                                if (!sheetContext.mounted) {
                                                  return;
                                                }
                                                setSheetState(
                                                  () => reviewPending = false,
                                                );
                                                onChanged();
                                              },
                                              child: const Text('确认保留'),
                                            ),
                                        ],
                                      ),
                                      if (aiReason.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          aiReason,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (all.isEmpty)
                                Text(
                                  '还没有标签，下面输入框可以新建',
                                  style: theme.textTheme.bodySmall,
                                )
                              else
                                for (final layer in TagLayer.values)
                                  if ((grouped[layer] ?? const [])
                                      .isNotEmpty) ...[
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 6,
                                        bottom: 4,
                                      ),
                                      child: Text(
                                        layer.displayName,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: theme.colorScheme.secondary,
                                        ),
                                      ),
                                    ),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        for (final tag in grouped[layer]!)
                                          FilterChip(
                                            label: Text(tag.name),
                                            selected: current.contains(tag.id),
                                            onSelected: (on) async {
                                              await TagService.setTag(
                                                db,
                                                bookId: book.id,
                                                tagId: tag.id,
                                                on: on,
                                              );
                                              if (!sheetContext.mounted) return;
                                              setSheetState(() {
                                                if (on) {
                                                  current.add(tag.id);
                                                } else {
                                                  current.remove(tag.id);
                                                }
                                                reviewPending = false;
                                              });
                                              onChanged();
                                            },
                                          ),
                                      ],
                                    ),
                                  ],
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 16, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: controller,
                                decoration: const InputDecoration(
                                  hintText: '新建标签，例如「日轻」',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                                onSubmitted: (_) => _addNew(
                                  db: db,
                                  book: book,
                                  controller: controller,
                                  all: all,
                                  current: current,
                                  isMounted: () => sheetContext.mounted,
                                  setSheetState: setSheetState,
                                  onChanged: onChanged,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () => _addNew(
                                db: db,
                                book: book,
                                controller: controller,
                                all: all,
                                current: current,
                                isMounted: () => sheetContext.mounted,
                                setSheetState: setSheetState,
                                onChanged: onChanged,
                              ),
                              child: const Text('添加'),
                            ),
                            const SizedBox(width: 4),
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(sheetContext).pop(),
                              child: const Text('完成'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  } finally {
    controller.dispose();
  }
}

Future<void> _addNew({
  required AppDatabase db,
  required Book book,
  required TextEditingController controller,
  required List<Tag> all,
  required Set<int> current,
  required bool Function() isMounted,
  required void Function(void Function()) setSheetState,
  required VoidCallback onChanged,
}) async {
  final name = controller.text.trim();
  if (name.isEmpty) return;
  final tag = await TagService.createTag(db, name);
  await TagService.setTag(db, bookId: book.id, tagId: tag.id, on: true);
  if (!isMounted()) return;
  controller.clear();
  setSheetState(() {
    if (!all.any((t) => t.id == tag.id)) all.add(tag);
    current.add(tag.id);
  });
  onChanged();
}
