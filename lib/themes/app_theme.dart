import 'package:blood_link/themes/colors.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Central Material 3 theme for Blood Link.
/// Crimson primary (AA contrast on white), warm neutral surfaces,
/// 12px radii, 48dp minimum touch targets.
class AppTheme {
  static const double radius = 12;

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: MyColors.primaryColor,
      brightness: Brightness.light,
    ).copyWith(
      primary: MyColors.primaryColor,
      onPrimary: Colors.white,
      primaryContainer: MyColors.primarySoft,
      onPrimaryContainer: MyColors.primaryDark,
      secondary: MyColors.secondaryColor,
      surface: MyColors.surfaceColor,
      onSurface: MyColors.textColor,
      onSurfaceVariant: MyColors.mutedTextColor,
      outline: MyColors.outlineColor,
      outlineVariant: MyColors.outlineColor,
      error: const Color(0xFFB3261E),
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: c, width: w),
        );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = base.textTheme.apply(
      bodyColor: MyColors.textColor,
      displayColor: MyColors.textColor,
    );

    return base.copyWith(
      scaffoldBackgroundColor: MyColors.backgroundColor,
      textTheme: text.copyWith(
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.5),
      ),
      // Crimson app bar: bold left-aligned title, white icons, light
      // status-bar icons, soft rounded bottom edge.
      appBarTheme: AppBarTheme(
        backgroundColor: MyColors.primaryColor,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        toolbarHeight: 64,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
      cardTheme: CardThemeData(
        color: MyColors.surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: MyColors.outlineColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MyColors.surfaceColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: MyColors.mutedTextColor),
        labelStyle: TextStyle(color: MyColors.mutedTextColor),
        border: border(MyColors.outlineColor),
        enabledBorder: border(const Color(0xFFD9C7C7)),
        focusedBorder: border(MyColors.primaryColor, 2),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 2),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MyColors.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 48),
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MyColors.primaryColor,
          minimumSize: const Size(64, 48),
          side: BorderSide(color: MyColors.primaryColor),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: MyColors.primaryColor,
          minimumSize: const Size(48, 48),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: MyColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: MyColors.surfaceColor,
        indicatorColor: MyColors.primarySoft,
        surfaceTintColor: Colors.transparent,
        height: 68,
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? MyColors.primaryColor
                  : MyColors.mutedTextColor,
            )),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: states.contains(WidgetState.selected)
                  ? MyColors.primaryColor
                  : MyColors.mutedTextColor,
            )),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: MyColors.secondaryColor,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MyColors.surfaceColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: DividerThemeData(color: MyColors.outlineColor, space: 1),
      progressIndicatorTheme:
          ProgressIndicatorThemeData(color: MyColors.primaryColor),
    );
  }
}
