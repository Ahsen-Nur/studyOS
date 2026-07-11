import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Analizler', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Günlük ve haftalık ivmeni sade metriklerle gör.',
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
    );
  }
}

class _AnalyticsContent extends StatelessWidget {
  const _AnalyticsContent({required this.sessions});

  final List<StudySession> sessions;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = _totalForDay(sessions, now);
    final yesterday = _totalForDay(
      sessions,
      now.subtract(const Duration(days: 1)),
    );
    final thisWeek = _totalForRange(
      sessions,
      _weekStart(now),
      _weekStart(now).add(const Duration(days: 7)),
    );
    final lastWeek = _totalForRange(
      sessions,
      _weekStart(now).subtract(const Duration(days: 7)),
      _weekStart(now),
    );
    final weeklyDelta = thisWeek - lastWeek;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _MetricCard(
              title: 'Bugün',
              value: formatDuration(today),
              icon: Icons.today_outlined,
              color: const Color(0xFFFFD166),
            ),
            _MetricCard(
              title: 'Düne göre',
              value: _formatDelta(today - yesterday),
              icon: Icons.trending_up_rounded,
              color: const Color(0xFFBDE0FE),
            ),
            _MetricCard(
              title: 'Bu hafta',
              value: formatDuration(thisWeek),
              icon: Icons.calendar_view_week_outlined,
              color: const Color(0xFFCDB4DB),
            ),
            _MetricCard(
              title: 'Haftalık ivme',
              value: _formatDelta(weeklyDelta),
              icon: Icons.auto_graph_rounded,
              color: const Color(0xFFFFAFCC),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Son 7 gün',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        ...List.generate(7, (index) {
          final day = DateTime(now.year, now.month, now.day - index);
          final total = _totalForDay(sessions, day);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _DayProgress(day: day, total: total),
          );
        }),
      ],
    );
  }

  Duration _totalForDay(List<StudySession> sessions, DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    return _totalForRange(
      sessions,
      start,
      start.add(const Duration(days: 1)),
    );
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CircleAvatar(
                backgroundColor: color,
                foregroundColor: const Color(0xFF202124),
                child: Icon(icon),
              ),
              const SizedBox(height: 18),
              Text(title, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(value, style: theme.textTheme.titleLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayProgress extends StatelessWidget {
  const _DayProgress({required this.day, required this.total});

  final DateTime day;
  final Duration total;

  @override
  Widget build(BuildContext context) {
    final progress = (total.inMinutes / 360).clamp(0.0, 1.0).toDouble();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 72,
              child: Text('${day.day}.${day.month}'),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(value: progress, minHeight: 10),
              ),
            ),
            const SizedBox(width: 14),
            SizedBox(
              width: 70,
              child: Text(
                formatDuration(total),
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
