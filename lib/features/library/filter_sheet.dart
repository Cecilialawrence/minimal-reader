import 'package:material_ui/material_ui.dart';

import '../../core/data/book_filter.dart';
import '../../core/data/database.dart';
import '../../core/domain/tag.dart';

/// 筛选面板：支持「仅看未归类」以及按层级分组的「包含 (AND) / 排除 (OR)」。
Future<BookFilter?> showFilterSheet(
  BuildContext context, {
  required List<Tag> tags,
  required BookFilter current,
}) {
  var filter = current;
  final rows = <_FilterRow>[];
  for (final layer in TagLayer.values) {
    final group = tags.where((t) => TagLayer.fromName(t.layer) == layer).toList();
    if (group.isEmpty) continue;
    rows.add(_FilterRow.header(layer.displayName));
    for (final tag in group) {
      rows.add(_FilterRow.tag(tag));
    }
  }

  return showModalBottomSheet<BookFilter>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (builderContext, setSheetState) {
          final theme = Theme.of(builderContext);
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(builderContext).height * 0.78,
              child: Column(
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(top: 10, bottom: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('筛选', style: theme.textTheme.titleMedium),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            FilterChip(
                              label: const Text('仅看未归类'),
                              selected: filter.onlyUncategorized,
                              onSelected: (_) => setSheetState(
                                () => filter = filter.toggleUncategorized(),
                              ),
                            ),
                            FilterChip(
                              label: const Text('仅看待确认'),
                              selected: filter.onlyPendingReview,
                              onSelected: (_) => setSheetState(
                                () => filter = filter.togglePendingReview(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '包含：同时具备所选标签；排除：命中任意一个就隐藏',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: tags.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                '还没有标签。\n先在书库长按一本书给它打标，再回来筛选。',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: rows.length,
                            itemBuilder: (context, index) {
                              final item = rows[index];
                              if (item.header != null) {
                                return Container(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 10, 16, 4),
                                  color: theme
                                      .colorScheme.surfaceContainerHighest
                                      .withValues(alpha: 0.45),
                                  child: Text(
                                    item.header!,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.secondary,
                                    ),
                                  ),
                                );
                              }
                              final tag = item.tag!;
                              return ListTile(
                                dense: true,
                                title: Text(tag.name),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FilterChip(
                                      label: const Text('包含'),
                                      selected:
                                          filter.includeTagIds.contains(tag.id),
                                      onSelected: (_) => setSheetState(
                                        () => filter =
                                            filter.toggleInclude(tag.id),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    FilterChip(
                                      label: const Text('排除'),
                                      selected:
                                          filter.excludeTagIds.contains(tag.id),
                                      onSelected: (_) => setSheetState(
                                        () => filter =
                                            filter.toggleExclude(tag.id),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        TextButton(
                          onPressed: () =>
                              setSheetState(() => filter = const BookFilter()),
                          child: const Text('清空'),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: () =>
                              Navigator.of(sheetContext).pop(filter),
                          child: const Text('应用'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _FilterRow {
  const _FilterRow.header(this.header) : tag = null;
  const _FilterRow.tag(this.tag) : header = null;

  final String? header;
  final Tag? tag;
}
