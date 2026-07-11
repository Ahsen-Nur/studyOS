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

class ScenicStudyBackdrop extends StatelessWidget {
  const ScenicStudyBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(painter: _ScenicStudyPainter()),
      ),
    );
  }
}

class _ScenicStudyPainter extends CustomPainter {
  const _ScenicStudyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFFFFF7E8), Color(0xFFFBE8F0)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final sun = Paint()..color = const Color(0xFFFFD166).withValues(alpha: 0.34);
    canvas.drawCircle(Offset(size.width * 0.93, size.height * 0.07), 150, sun);

    final pinkCloud = Paint()
      ..color = const Color(0xFFFFAFCC).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i += 1) {
      final path = Path()
        ..moveTo(size.width * (0.18 + i * 0.08), size.height * 0.18)
        ..cubicTo(
          size.width * (0.25 + i * 0.08),
          size.height * 0.10,
          size.width * (0.34 + i * 0.08),
          size.height * 0.25,
          size.width * (0.42 + i * 0.08),
          size.height * 0.16,
        );
      canvas.drawPath(path, pinkCloud);
    }

    final farHill = Paint()..color = const Color(0xFFCDB4DB).withValues(alpha: 0.32);
    final farPath = Path()
      ..moveTo(0, size.height * 0.78)
      ..cubicTo(
        size.width * 0.20,
        size.height * 0.64,
        size.width * 0.40,
        size.height * 0.86,
        size.width * 0.58,
        size.height * 0.70,
      )
      ..cubicTo(
        size.width * 0.76,
        size.height * 0.55,
        size.width * 0.86,
        size.height * 0.82,
        size.width,
        size.height * 0.67,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(farPath, farHill);

    final nearHill = Paint()..color = const Color(0xFFB7E4C7).withValues(alpha: 0.46);
    final nearPath = Path()
      ..moveTo(0, size.height * 0.86)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.76,
        size.width * 0.42,
        size.height * 0.92,
        size.width * 0.64,
        size.height * 0.80,
      )
      ..cubicTo(
        size.width * 0.82,
        size.height * 0.70,
        size.width * 0.92,
        size.height * 0.91,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(nearPath, nearHill);

    final grass = Paint()
      ..color = const Color(0xFF2DAA79).withValues(alpha: 0.22)
      ..strokeWidth = 2;
    for (var i = 0; i < 44; i += 1) {
      final x = size.width * i / 43;
      final base = size.height * (0.91 + (i % 4) * 0.01);
      canvas.drawLine(Offset(x, size.height), Offset(x + 18, base), grass);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
