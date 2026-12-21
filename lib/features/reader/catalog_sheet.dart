import 'package:material_ui/material_ui.dart';

import '../../core/data/database.dart';

/// 目录面板：列出全部章节，当前章高亮，点选返回章节索引。
Future<int?> showCatalogSheet(
  BuildContext context, {
  required List<Chapter> chapters,
  required int currentIndex,
  required Color background,
  required Color foreground,
  required Color secondary,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: background,
    builder: (sheetContext) => _CatalogSheetBody(
      chapters: chapters,
      currentIndex: currentIndex,
      foreground: foreground,
      secondary: secondary,
    ),
  );
}

class _CatalogSheetBody extends StatefulWidget {
  const _CatalogSheetBody({
    required this.chapters,
    required this.currentIndex,
    required this.foreground,
    required this.secondary,
  });

  final List<Chapter> chapters;
  final int currentIndex;
  final Color foreground;
  final Color secondary;

  @override
  State<_CatalogSheetBody> createState() => _CatalogSheetBodyState();
}

class _CatalogSheetBodyState extends State<_CatalogSheetBody> {
  static const double _itemExtent = 52.0;
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    final initialOffset =
        (widget.currentIndex * _itemExtent - 120).clamp(0.0, double.infinity);
    _controller = ScrollController(initialScrollOffset: initialOffset);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 4),
                decoration: BoxDecoration(
                  color: widget.secondary.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Row(
                children: [
                  Text(
                    '目录',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: widget.foreground,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '共 ${widget.chapters.length} 章',
                    style: TextStyle(fontSize: 12, color: widget.secondary),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemExtent: _itemExtent,
                controller: _controller,
                itemCount: widget.chapters.length,
                itemBuilder: (context, index) {
                  final selected = index == widget.currentIndex;
                  return InkWell(
                    onTap: () => Navigator.of(context).pop(index),
                    child: Container(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: selected
                            ? widget.secondary.withValues(alpha: 0.12)
                            : null,
                        border: selected
                            ? Border(
                                left: BorderSide(
                                  color: widget.foreground,
                                  width: 3,
                                ),
                              )
                            : null,
                      ),
                      child: Text(
                        widget.chapters[index].title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          color: selected ? widget.foreground : widget.secondary,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
