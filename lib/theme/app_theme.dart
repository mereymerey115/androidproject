import 'package:flutter/material.dart';

const leaf = Color(0xFF5E9A3F);
const pink = Color(0xFFF29BC4);
const rose = Color(0xFFE0569A);
const cream = Color(0xFFFFF7FA);
const blush = Color(0xFFFDE4EF);
const mint = Color(0xFFE3F4D7);
const lilac = Color(0xFFE9DDF8);
const yellow = Color(0xFFF7D774);
const plum = Color(0xFF6B3A5B);

const fairyGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0xFFFCD9EA),
    Color(0xFFF3E6FA),
    Color(0xFFDDF1CF),
  ],
);

LinearGradient pageGradient(bool dark) {
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: dark
        ? const [Color(0xFF2A1C29), Color(0xFF17201A)]
        : const [Color(0xFFFFEEF6), Color(0xFFF1F9EA)],
  );
}

ThemeData floraTheme(bool dark) {
  final base = ColorScheme.fromSeed(
    seedColor: rose,
    brightness: dark ? Brightness.dark : Brightness.light,
  );

  final colors = base.copyWith(
    primary: dark ? pink : rose,
    onPrimary: dark ? const Color(0xFF3E1230) : Colors.white,
    secondary: dark ? const Color(0xFFA6D68A) : leaf,
    tertiary: yellow,
    surface: dark ? const Color(0xFF241A23) : cream,
    primaryContainer: dark ? const Color(0xFF5A2547) : blush,
    onPrimaryContainer: dark ? blush : plum,
    secondaryContainer: dark ? const Color(0xFF2F4426) : mint,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,

    scaffoldBackgroundColor:
    dark ? const Color(0xFF241A23) : cream,

    appBarTheme: AppBarTheme(
      backgroundColor:
      dark ? const Color(0xFF241A23) : cream,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: dark ? blush : plum,
    ),

    cardTheme: CardThemeData(
      elevation: 3,
      color: dark ? const Color(0xFF2E2130) : Colors.white,
      surfaceTintColor: Colors.transparent,
      shadowColor: rose.withValues(alpha: dark ? .25 : .18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(
          color: pink.withValues(alpha: dark ? .25 : .35),
        ),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: dark ? const Color(0xFF2E2130) : Colors.white,
      selectedColor: dark ? const Color(0xFF5A2547) : blush,
      side: BorderSide(color: pink.withValues(alpha: .5)),
      labelStyle: TextStyle(
        color: dark ? blush : plum,
        fontWeight: FontWeight.w600,
      ),
      checkmarkColor: rose,
      shape: const StadiumBorder(),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF2E2130) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(color: pink.withValues(alpha: .4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(color: pink.withValues(alpha: .4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 2,
        shadowColor: rose.withValues(alpha: .4),
        padding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 16,
        ),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: .3,
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: dark ? blush : plum,
        shape: const StadiumBorder(),
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? pink : plum,
      contentTextStyle: TextStyle(
        color: dark ? plum : Colors.white,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark
          ? const Color(0xFF241A23).withValues(alpha: .95)
          : Colors.white.withValues(alpha: .92),
      surfaceTintColor: Colors.transparent,
      indicatorColor: dark ? const Color(0xFF5A2547) : blush,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);

        return IconThemeData(
          color: selected
              ? colors.primary
              : (dark ? blush : plum).withValues(alpha: .7),
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);

        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          color: selected ? colors.primary : (dark ? blush : plum),
        );
      }),
    ),

    dividerTheme: DividerThemeData(
      color: pink.withValues(alpha: .3),
    ),

    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: blush,
    ),
  );
}