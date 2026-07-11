import 'package:flutter/material.dart';

const _ink = Color(0xFF202124);
const _paper = Color(0xFFFBF7EF);
const _surface = Color(0xFFFFFCF7);
const _primary = Color(0xFF7C3AED);
const _secondary = Color(0xFFFF8A5B);

ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: _primary,
    brightness: Brightness.light,
    surface: _paper,
    primary: _primary,
    secondary: _secondary,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: _paper,
    fontFamily: 'Avenir Next',
    textTheme: _textTheme,
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: _surface,
      indicatorColor: const Color(0xFFEDE3FF),
      selectedIconTheme: const IconThemeData(color: _primary),
      selectedLabelTextStyle: _textTheme.labelLarge?.copyWith(color: _ink),
      unselectedLabelTextStyle: _textTheme.labelLarge?.copyWith(
        color: const Color(0xFF6B645D),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: _surface,
      indicatorColor: const Color(0xFFEDE3FF),
      labelTextStyle: WidgetStatePropertyAll(_textTheme.labelMedium),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: _surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFE8DFD2)),
        borderRadius: BorderRadius.circular(28),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        textStyle: _textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF3EDE3),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      hintStyle: _textTheme.bodyMedium?.copyWith(
        color: const Color(0xFF8A8178),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFFEDE3FF);
          }
          return _surface;
        }),
        foregroundColor: const WidgetStatePropertyAll(_ink),
        side: const WidgetStatePropertyAll(
          BorderSide(color: Color(0xFFE2D8CC)),
        ),
      ),
    ),
  );
}

final _textTheme = TextTheme(
  displayLarge: const TextStyle(
    color: _ink,
    fontSize: 64,
    fontWeight: FontWeight.w800,
    letterSpacing: -2,
  ),
  displaySmall: const TextStyle(
    color: _ink,
    fontSize: 42,
    fontWeight: FontWeight.w800,
    letterSpacing: -1,
  ),
  headlineMedium: const TextStyle(
    color: _ink,
    fontSize: 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
  ),
  headlineSmall: const TextStyle(
    color: _ink,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
  ),
  titleLarge: const TextStyle(
    color: _ink,
    fontSize: 22,
    fontWeight: FontWeight.w800,
  ),
  titleMedium: const TextStyle(
    color: _ink,
    fontSize: 17,
    fontWeight: FontWeight.w800,
  ),
  bodyLarge: TextStyle(
    color: _ink.withValues(alpha: 0.78),
    fontSize: 16,
    fontWeight: FontWeight.w600,
  ),
  bodyMedium: TextStyle(
    color: _ink.withValues(alpha: 0.76),
    fontSize: 14,
    fontWeight: FontWeight.w600,
  ),
  bodySmall: TextStyle(
    color: _ink.withValues(alpha: 0.58),
    fontSize: 12,
    fontWeight: FontWeight.w600,
  ),
  labelLarge: const TextStyle(
    color: _ink,
    fontSize: 14,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.2,
  ),
  labelMedium: TextStyle(
    color: _ink.withValues(alpha: 0.7),
    fontSize: 12,
    fontWeight: FontWeight.w800,
  ),
);

class DecorativeBlob extends StatelessWidget {
  const DecorativeBlob({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -90,
            right: -70,
            child: _Blob(
              size: 230,
              color: const Color(0xFFFFD166).withValues(alpha: 0.28),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -90,
            child: _Blob(
              size: 260,
              color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
