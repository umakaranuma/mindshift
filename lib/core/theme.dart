import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Calm Bento-Grid Dark UI tokens (BRD §5).
class C {
  static const bg = Color(0xFF0B0D10);
  static const card = Color(0xFF151921);
  static const card2 = Color(0xFF1B212C);
  static const border = Color(0xFF232A36);
  static const mint = Color(0xFF2EE59D);
  static const coral = Color(0xFFFF6B6B);
  static const sky = Color(0xFF5C9DFF);
  static const amber = Color(0xFFFFB84D);
  static const violet = Color(0xFFA78BFA);
  static const text = Color(0xFFE6ECF5);
  static const muted = Color(0xFF9AA5B8);
  static const faint = Color(0xFF5E6878);
}

const tnum = [FontFeature.tabularFigures()];

TextStyle num(
  double size, {
  FontWeight w = FontWeight.w700,
  Color color = C.text,
}) => TextStyle(
  fontSize: size,
  fontWeight: w,
  color: color,
  fontFeatures: tnum,
  height: 1.1,
  letterSpacing: -0.5,
);

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: C.bg,
    colorScheme: const ColorScheme.dark(
      primary: C.mint,
      onPrimary: C.bg,
      secondary: C.sky,
      error: C.coral,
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
    appBarTheme: const AppBarTheme(
      backgroundColor: C.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    dividerColor: C.border,
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: C.mint,
      inactiveTrackColor: C.border,
      thumbColor: C.mint,
      overlayColor: C.mint.withValues(alpha: .12),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? C.bg : C.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? C.mint : C.card2,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? C.mint : C.border,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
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
        side: const BorderSide(color: C.border),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: C.card2,
      contentTextStyle: const TextStyle(color: C.text),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
