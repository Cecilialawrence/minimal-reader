import 'package:material_ui/material_ui.dart';

import '../core/data/database.dart';

/// 全局应用外观主题：极简纸质书（默认）/ 护眼米黄 / 夜间深色。
enum AppAppearance {
  paper('paper', '纸书', Color(0xFFF8F5EF), Color(0xFF6E4E37)),
  eyecare('eyecare', '护眼', Color(0xFFEFE6D2), Color(0xFF5C6B4E)),
  dark('dark', '深色', Color(0xFF161614), Color(0xFFC39E79));

  const AppAppearance(this.keyName, this.label, this.swatchBg, this.swatchAccent);

  final String keyName;
  final String label;
  final Color swatchBg;
  final Color swatchAccent;

  static AppAppearance fromName(String? value) {
    for (final item in AppAppearance.values) {
      if (item.keyName == value) return item;
    }
    return AppAppearance.paper;
  }
}

/// 全局外观主题持久化（存 SQLite `settings` 表）。
class AppAppearanceStore {
  AppAppearanceStore._();

  static const String settingKey = 'app.appearance';

  static Future<AppAppearance> load(AppDatabase db) async {
    final row = await (db.select(db.settings)
          ..where((t) => t.key.equals(settingKey)))
        .getSingleOrNull();
    return AppAppearance.fromName(row?.value);
  }

  static Future<void> save(AppDatabase db, AppAppearance appearance) async {
    await db.into(db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: settingKey,
            value: appearance.keyName,
          ),
        );
  }
}

/// 「素纸 · 墨韵」极简纸质书主题构造器。
class AppTheme {
  AppTheme._();

  static ThemeData of(AppAppearance appearance) {
    return switch (appearance) {
      AppAppearance.paper => _build(
          brightness: Brightness.light,
          scaffoldBg: const Color(0xFFF8F5EF),
          surface: const Color(0xFFFFFDF9),
          surfaceVariant: const Color(0xFFF0EAE0),
          ink: const Color(0xFF24211D),
          inkSecondary: const Color(0xFF736B60),
          accent: const Color(0xFF6E4E37),
          onAccent: const Color(0xFFFFFDF9),
          accentContainer: const Color(0xFFEBE1D5),
          onAccentContainer: const Color(0xFF3E291A),
          border: const Color(0xFFE5DDD0),
          error: const Color(0xFFA84232),
          errorContainer: const Color(0xFFF6E2DE),
          onErrorContainer: const Color(0xFF6B2218),
        ),
      AppAppearance.eyecare => _build(
          brightness: Brightness.light,
          scaffoldBg: const Color(0xFFEFE6D2),
          surface: const Color(0xFFF6EFE0),
          surfaceVariant: const Color(0xFFE5D9BE),
          ink: const Color(0xFF33291C),
          inkSecondary: const Color(0xFF72634C),
          accent: const Color(0xFF5C6B4E),
          onAccent: const Color(0xFFF8F4EA),
          accentContainer: const Color(0xFFDDE3D3),
          onAccentContainer: const Color(0xFF2C3623),
          border: const Color(0xFFD9CCB0),
          error: const Color(0xFFA44A35),
          errorContainer: const Color(0xFFF2DDD6),
          onErrorContainer: const Color(0xFF612516),
        ),
      AppAppearance.dark => _build(
          brightness: Brightness.dark,
          scaffoldBg: const Color(0xFF161614),
          surface: const Color(0xFF201F1C),
          surfaceVariant: const Color(0xFF2B2925),
          ink: const Color(0xFFDFDAD0),
          inkSecondary: const Color(0xFF968F83),
          accent: const Color(0xFFC39E79),
          onAccent: const Color(0xFF1D1812),
          accentContainer: const Color(0xFF3A3026),
          onAccentContainer: const Color(0xFFEBD7C2),
          border: const Color(0xFF32302B),
          error: const Color(0xFFE07A66),
          errorContainer: const Color(0xFF47251F),
          onErrorContainer: const Color(0xFFF6C6BC),
        ),
    };
  }

  static ThemeData _build({
    required Brightness brightness,
    required Color scaffoldBg,
    required Color surface,
    required Color surfaceVariant,
    required Color ink,
    required Color inkSecondary,
    required Color accent,
    required Color onAccent,
    required Color accentContainer,
    required Color onAccentContainer,
    required Color border,
    required Color error,
    required Color errorContainer,
    required Color onErrorContainer,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: onAccent,
      primaryContainer: accentContainer,
      onPrimaryContainer: onAccentContainer,
      secondary: inkSecondary,
      onSecondary: surface,
      secondaryContainer: surfaceVariant,
      onSecondaryContainer: ink,
      tertiary: accent,
      onTertiary: onAccent,
      error: error,
      onError: onAccent,
      errorContainer: errorContainer,
      onErrorContainer: onErrorContainer,
      surface: surface,
      onSurface: ink,
      surfaceContainerHighest: surfaceVariant,
      onSurfaceVariant: inkSecondary,
      outline: border,
      outlineVariant: border.withValues(alpha: 0.7),
      shadow: Colors.black12,
      scrim: Colors.black54,
      inverseSurface: ink,
      onInverseSurface: surface,
      inversePrimary: accentContainer,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      canvasColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 19,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        shape: Border(bottom: BorderSide(color: border, width: 0.8)),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border, width: 0.9),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 0.8,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: accentContainer,
        side: BorderSide(color: border, width: 0.9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelStyle: TextStyle(color: ink, fontSize: 13),
        secondaryLabelStyle: TextStyle(color: onAccentContainer, fontSize: 13),
        checkmarkColor: onAccentContainer,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border, width: 0.9),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: accent, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: border, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: inkSecondary,
        textColor: ink,
      ),
    );
  }
}
