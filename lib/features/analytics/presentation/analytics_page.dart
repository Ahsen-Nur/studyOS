import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/app/theme.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    return SafeArea(
      child: Stack(
        children: <Widget>[
          const DecorativeBlob(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Analizler',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'İvmeni grafiklerle gör; küçük artışlar bile görünür olsun.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: sessions.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) =>
                        const Center(child: Text('Analizler yüklenemedi.')),
                    data: (items) => _AnalyticsContent(sessions: items),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsContent extends StatelessWidget {
  const _AnalyticsContent({required this.sessions});

  final List<StudySession> sessions;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daySeries = List<_ChartPoint>.generate(7, (index) {
      final day = DateTime(now.year, now.month, now.day - (6 - index));
      return _ChartPoint(
        label: '${day.day}.${day.month}',
        value: _totalForDay(sessions, day).inMinutes.toDouble(),
      );
    });
    final weekSeries = List<_ChartPoint>.generate(8, (index) {
      final weekStart = _weekStart(
        now,
      ).subtract(Duration(days: (7 - index) * 7));
      final total = _totalForRange(
        sessions,
        weekStart,
        weekStart.add(const Duration(days: 7)),
      );
      return _ChartPoint(
        label: '${weekStart.day}.${weekStart.month}',
        value: total.inMinutes.toDouble(),
      );
    });

    final today = Duration(minutes: daySeries.last.value.round());
    final thisWeek = Duration(minutes: weekSeries.last.value.round());
    final previousWeek = Duration(
      minutes: weekSeries[weekSeries.length - 2].value.round(),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _MetricChip(
              title: 'Bugün',
              value: formatDuration(today),
              color: const Color(0xFFFFD166),
              icon: Icons.today_rounded,
            ),
            _MetricChip(
              title: 'Bu hafta',
              value: formatDuration(thisWeek),
              color: const Color(0xFFBDE0FE),
              icon: Icons.calendar_view_week_rounded,
            ),
            _MetricChip(
              title: 'Haftalık ivme',
              value: _formatDelta(thisWeek - previousWeek),
              color: const Color(0xFFFFAFCC),
              icon: Icons.show_chart_rounded,
            ),
          ],
        ),
        const SizedBox(height: 18),
        _ChartCard(
          title: 'Son 7 gün',
          subtitle: 'Günlük çalışma süresi',
          child: _SoftBarChart(points: daySeries),
        ),
        const SizedBox(height: 16),
        _ChartCard(
          title: 'Haftalık ivme',
          subtitle: 'Son 8 haftanın toplamı',
          child: _SoftLineChart(points: weekSeries),
        ),
      ],
    );
  }

  Duration _totalForDay(List<StudySession> sessions, DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    return _totalForRange(sessions, start, start.add(const Duration(days: 1)));
  }

  Duration _totalForRange(
    List<StudySession> sessions,
    DateTime from,
    DateTime until,
  ) {
    return sessions
        .where(
          (session) =>
              !session.startedAt.isBefore(from) &&
              session.startedAt.isBefore(until),
        )
        .fold<Duration>(
          Duration.zero,
          (sum, session) => sum + session.duration,
        );
  }

  DateTime _weekStart(DateTime value) {
    final day = DateTime(value.year, value.month, value.day);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  String _formatDelta(Duration value) {
    if (value == Duration.zero) return '0 dk';
    final prefix = value.isNegative ? '-' : '+';
    return '$prefix${formatDuration(value.abs())}';
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String title;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8DFD2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: color,
              foregroundColor: const Color(0xFF202124),
              child: Icon(icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: theme.textTheme.bodySmall),
                  Text(value, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(subtitle, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 18),
            SizedBox(height: 240, child: child),
          ],
        ),
      ),
    );
  }
}

class _SoftBarChart extends StatelessWidget {
  const _SoftBarChart({required this.points});

  final List<_ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BarChartPainter(
        points: points,
        textStyle: Theme.of(context).textTheme.bodySmall!,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _SoftLineChart extends StatelessWidget {
  const _SoftLineChart({required this.points});

  final List<_ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LineChartPainter(
        points: points,
        textStyle: Theme.of(context).textTheme.bodySmall!,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ChartPoint {
  const _ChartPoint({required this.label, required this.value});

  final String label;
  final double value;
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({required this.points, required this.textStyle});

  final List<_ChartPoint> points;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final maxValue = points.fold<double>(
      60,
      (max, point) => point.value > max ? point.value : max,
    );
    final chartHeight = size.height - 42;
    final slotWidth = size.width / points.length;
    final barWidth = slotWidth * 0.48;
    final track = Paint()
      ..color = const Color(0xFFEDE3FF)
      ..style = PaintingStyle.fill;
    final fill = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFF7C3AED), Color(0xFFFF8A5B)],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
      ).createShader(Offset.zero & size);

    for (var i = 0; i < points.length; i += 1) {
      final point = points[i];
      final centerX = slotWidth * i + slotWidth / 2;
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - barWidth / 2, 8, barWidth, chartHeight),
        const Radius.circular(18),
      );
      canvas.drawRRect(trackRect, track);

      final barHeight = (point.value / maxValue).clamp(0.04, 1.0) * chartHeight;
      final barRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - barWidth / 2,
          8 + chartHeight - barHeight,
          barWidth,
          barHeight,
        ),
        const Radius.circular(18),
      );
      canvas.drawRRect(barRect, fill);
      _drawLabel(canvas, point.label, Offset(centerX, size.height - 22));
      _drawLabel(
        canvas,
        '${point.value.round()} dk',
        Offset(centerX, 0),
        scale: 0.86,
      );
    }
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset center, {
    double scale = 1,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: textStyle.copyWith(fontSize: textStyle.fontSize! * scale),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(canvas, Offset(center.dx - painter.width / 2, center.dy));
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.textStyle != textStyle;
  }
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({required this.points, required this.textStyle});

  final List<_ChartPoint> points;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final chartRect = Rect.fromLTWH(8, 12, size.width - 16, size.height - 56);
    final maxValue = points.fold<double>(
      60,
      (max, point) => point.value > max ? point.value : max,
    );
    final gridPaint = Paint()
      ..color = const Color(0xFFE8DFD2)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i += 1) {
      final y = chartRect.top + chartRect.height * i / 3;
      canvas.drawLine(
        Offset(chartRect.left, y),
        Offset(chartRect.right, y),
        gridPaint,
      );
    }

    final pointsOnCanvas = <Offset>[];
    for (var i = 0; i < points.length; i += 1) {
      final x = chartRect.left + chartRect.width * i / (points.length - 1);
      final y =
          chartRect.bottom -
          (points[i].value / maxValue).clamp(0.0, 1.0) * chartRect.height;
      pointsOnCanvas.add(Offset(x, y));
    }

    final fillPath = Path()..moveTo(pointsOnCanvas.first.dx, chartRect.bottom);
    for (final point in pointsOnCanvas) {
      fillPath.lineTo(point.dx, point.dy);
    }
    fillPath
      ..lineTo(pointsOnCanvas.last.dx, chartRect.bottom)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            const Color(0xFF7C3AED).withValues(alpha: 0.18),
            const Color(0xFFFFAFCC).withValues(alpha: 0.04),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(chartRect),
    );

    final linePath = Path()
      ..moveTo(pointsOnCanvas.first.dx, pointsOnCanvas.first.dy);
    for (var i = 1; i < pointsOnCanvas.length; i += 1) {
      final previous = pointsOnCanvas[i - 1];
      final current = pointsOnCanvas[i];
      final controlX = (previous.dx + current.dx) / 2;
      linePath.cubicTo(
        controlX,
        previous.dy,
        controlX,
        current.dy,
        current.dx,
        current.dy,
      );
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = const Color(0xFF7C3AED)
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    final dotPaint = Paint()..color = const Color(0xFFFF8A5B);
    for (var i = 0; i < pointsOnCanvas.length; i += 1) {
      canvas.drawCircle(pointsOnCanvas[i], 6, dotPaint);
      _drawLabel(
        canvas,
        points[i].label,
        Offset(pointsOnCanvas[i].dx, size.height - 28),
      );
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset center) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(canvas, Offset(center.dx - painter.width / 2, center.dy));
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.textStyle != textStyle;
  }
}
