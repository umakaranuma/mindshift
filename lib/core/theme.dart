import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Calm Bento-Grid design tokens (BRD §5) with a dark and a light palette.
///
/// Colours are getters so every widget picks up the active palette on its
/// next build. [ThemeController] flips [C.dark] and forces a tree rebuild.
class C {
  static bool dark = true;

  static Color _p(int d, int l) => Color(dark ? d : l);

  // surfaces
  // Light mode is pure white and flat: no tinted greys, gradients or shadows.
  static Color get bg => _p(0xFF0B0D10, 0xFFFFFFFF);
  static Color get card => _p(0xFF151921, 0xFFFFFFFF);
  static Color get card2 => _p(0xFF1B212C, 0xFFF4F6F9);
  static Color get border => _p(0xFF232A36, 0xFFDDE2EA);
  // accents (slightly deeper in light mode for contrast on white)
  static Color get mint => _p(0xFF2EE59D, 0xFF0B9A68);
  static Color get coral => _p(0xFFFF6B6B, 0xFFE5484D);
  static Color get sky => _p(0xFF5C9DFF, 0xFF2F6FED);
  static Color get amber => _p(0xFFFFB84D, 0xFFC77700);
  static Color get violet => _p(0xFFA78BFA, 0xFF7C5CE0);
  // text
  static Color get text => _p(0xFFE6ECF5, 0xFF0B1220);
  static Color get muted => _p(0xFF9AA5B8, 0xFF4B5565);
  static Color get faint => _p(0xFF5E6878, 0xFF9AA3B2);

  /// Foreground used on top of a solid accent fill (buttons, check marks).
  static Color get onAccent => _p(0xFF0B0D10, 0xFFFFFFFF);
}

const tnum = [FontFeature.tabularFigures()];

TextStyle num(double size, {FontWeight w = FontWeight.w700, Color? color}) =>
    TextStyle(
      fontSize: size,
      fontWeight: w,
      color: color ?? C.text,
      fontFeatures: tnum,
      height: 1.1,
      letterSpacing: -0.5,
    );

ThemeData buildTheme() {
  final dark = C.dark;
  final base = ThemeData(
    brightness: dark ? Brightness.dark : Brightness.light,
    useMaterial3: true,
    scaffoldBackgroundColor: C.bg,
    colorScheme: ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: C.mint,
      onPrimary: C.onAccent,
      secondary: C.sky,
      onSecondary: C.onAccent,
      error: C.coral,
      onError: C.onAccent,
      surface: C.card,
      onSurface: C.text,
    ),
  );
  final text = GoogleFonts.interTextTheme(
    base.textTheme,
  ).apply(bodyColor: C.text, displayColor: C.text);
  return base.copyWith(
    textTheme: text,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: C.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    dividerColor: C.border,
    dividerTheme: DividerThemeData(color: C.border, thickness: 1),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: C.mint,
      inactiveTrackColor: C.border,
      thumbColor: C.mint,
      overlayColor: C.mint.withValues(alpha: .12),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? C.onAccent : C.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? C.mint : C.card2,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? C.mint : C.border,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: C.card,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: C.card,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: C.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: C.border),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? C.card2 : const Color(0xFF111827),
      elevation: 0,
      contentTextStyle: TextStyle(color: dark ? C.text : Colors.white),
      actionTextColor: dark ? C.mint : const Color(0xFF5EEAB4),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// Which palette the user asked for.
enum AppThemeMode { system, light, dark }

/// Resolves [AppThemeMode] to a palette and repaints the whole widget tree
/// (token getters are read at build time, so const widgets need a nudge).
class ThemeController {
  static void apply(AppThemeMode mode) {
    final platformDark =
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
    C.dark = switch (mode) {
      AppThemeMode.dark => true,
      AppThemeMode.light => false,
      AppThemeMode.system => platformDark,
    };
  }

  static void repaintAll() {
    void visit(Element e) {
      e.markNeedsBuild();
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
  }
}
