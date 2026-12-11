import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Paleta "gaucha": cuero, crema, rojo punzó y dorado.
class C {
  static const bg = Color(0xFF1F140C);
  static const surface = Color(0xFF2F2116);
  static const surface2 = Color(0xFF3B2A1C);
  static const border = Color(0xFF55402C);
  static const nav = Color(0xFF1A1206);
  static const text = Color(0xFFF4E7CC);
  static const muted = Color(0xFFC9B490);
  static const gold = Color(0xFFE2B04F);
  static const red = Color(0xFFA8322A);
  static const onRed = Color(0xFFF6EBD3);
  static const celeste = Color(0xFF9CCBEA);
  static const wood = Color(0xFFE9C98B);
  static const head = Color(0xFFD2472E);
  static const live = Color(0xFF7BC67E);
}

TextStyle rye(double size, {Color color = C.text}) =>
    GoogleFonts.rye(fontSize: size, color: color, height: 1.15);

TextStyle slab(double size,
        {Color color = C.text, FontWeight weight = FontWeight.w700}) =>
    GoogleFonts.zillaSlab(fontSize: size, color: color, fontWeight: weight);

const muted13 = TextStyle(fontSize: 13, color: C.muted);
const muted12 = TextStyle(fontSize: 12, color: C.muted);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: C.gold,
    brightness: Brightness.dark,
  ).copyWith(
    primary: C.gold,
    onPrimary: C.nav,
    secondary: C.red,
    onSecondary: C.onRed,
    surface: C.bg,
    onSurface: C.text,
    error: const Color(0xFFE59A8E),
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: C.bg,
  );
  final radius = BorderRadius.circular(12);
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: C.text, displayColor: C.text),
    appBarTheme: const AppBarTheme(
      backgroundColor: C.bg,
      foregroundColor: C.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.bg,
      labelStyle: const TextStyle(color: C.muted),
      hintStyle: const TextStyle(color: C.muted),
      border: OutlineInputBorder(
          borderRadius: radius, borderSide: const BorderSide(color: C.border)),
      enabledBorder: OutlineInputBorder(
          borderRadius: radius, borderSide: const BorderSide(color: C.border)),
      focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: C.gold, width: 1.5)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.red,
        foregroundColor: C.onRed,
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: C.text,
        side: const BorderSide(color: C.border),
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: C.gold),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: C.nav,
      indicatorColor: C.surface2,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: s.contains(WidgetState.selected) ? C.gold : C.muted)),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? C.gold : C.muted)),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: C.text,
      contentTextStyle: TextStyle(color: C.bg, fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: const DialogThemeData(backgroundColor: C.surface),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: C.surface),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? C.onRed : C.muted),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? C.red : C.surface2),
    ),
  );
}
