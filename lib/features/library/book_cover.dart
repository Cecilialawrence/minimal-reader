import 'package:material_ui/material_ui.dart';

/// TXT 极简纸质书文字封面（AC-35）。
///
/// 按书名哈希映射到 8 组传统低饱和书衣配色，带左侧书脊条与内框线，
/// 让无封面 TXT 在书库中具备纸质书装帧质感与视觉辨识度。
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.title,
    this.width = 42,
    this.height = 58,
  });

  final String title;
  final double width;
  final double height;

  static const List<({Color cover, Color spine, Color ink})> _palettes = [
    // 靛青
    (cover: Color(0xFFE7ECF0), spine: Color(0xFF526A7E), ink: Color(0xFF2C3E4F)),
    // 竹青
    (cover: Color(0xFFE8EFE7), spine: Color(0xFF5B7558), ink: Color(0xFF2E422C)),
    // 赭石
    (cover: Color(0xFFF2E9E1), spine: Color(0xFF8E6346), ink: Color(0xFF4D311E)),
    // 黛灰
    (cover: Color(0xFFECEBE8), spine: Color(0xFF6B6862), ink: Color(0xFF363430)),
    // 茶褐
    (cover: Color(0xFFF0EBDF), spine: Color(0xFF836F4E), ink: Color(0xFF463924)),
    // 豆沙
    (cover: Color(0xFFF2E8E8), spine: Color(0xFF8B5E61), ink: Color(0xFF4E2F31)),
    // 松烟
    (cover: Color(0xFFE8ECEB), spine: Color(0xFF4D6B68), ink: Color(0xFF263B39)),
    // 绛紫灰
    (cover: Color(0xFFEEEAF0), spine: Color(0xFF6F5D78), ink: Color(0xFF3C2F42)),
  ];

  static String _shortGlyph(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(RegExp(r'^[《「【\[\(（\s]+'), '')
        .replaceAll(RegExp(r'[》」】\]\)）\s]+$'), '');
    if (cleaned.isEmpty) return '书';
    return String.fromCharCode(cleaned.runes.first);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hash = title.codeUnits.fold<int>(0, (acc, c) => (acc * 31 + c) & 0x7FFFFFFF);
    final p = _palettes[hash % _palettes.length];
    final coverColor = isDark
        ? Color.lerp(p.spine, const Color(0xFF1C1B18), 0.72)!
        : p.cover;
    final inkColor = isDark
        ? Color.lerp(p.cover, const Color(0xFFECE7DD), 0.65)!
        : p.ink;
    final glyph = _shortGlyph(title);
    final compact = width < 38;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: coverColor,
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(2),
          right: Radius.circular(5),
        ),
        border: Border.all(
          color: p.spine.withValues(alpha: isDark ? 0.45 : 0.28),
          width: 0.9,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: compact ? 3.5 : 4.5,
            decoration: BoxDecoration(
              color: p.spine.withValues(alpha: isDark ? 0.85 : 0.78),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(1.5),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(compact ? 3 : 4),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: p.spine.withValues(alpha: isDark ? 0.28 : 0.2),
                    width: 0.6,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
                alignment: Alignment.center,
                child: Text(
                  glyph,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: compact ? 13 : 16,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: inkColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
