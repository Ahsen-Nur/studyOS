import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Takvim', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Çalışma günlerini günlük toplamlarla takip et.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: sessions.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, stack) =>
                    const Center(child: Text('Takvim yüklenemedi.')),
                data: (items) {
                  final grouped = _groupByDay(items);
                  if (grouped.isEmpty) {
                    return const Center(child: Text('Henüz takvim kaydı yok.'));
                  }
                  final days = grouped.keys.toList()
                    ..sort((a, b) => b.compareTo(a));
                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 32),
                    itemCount: days.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final day = days[index];
                      final daySessions = grouped[day]!;
                      final total = daySessions.fold<Duration>(
                        Duration.zero,
                        (sum, session) => sum + session.duration,
                      );
                      return _CalendarDayCard(
                        day: day,
                        total: total,
                        sessionCount: daySessions.length,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<DateTime, List<StudySession>> _groupByDay(List<StudySession> sessions) {
    final grouped = <DateTime, List<StudySession>>{};
    for (final session in sessions) {
      final day = DateTime(
        session.startedAt.year,
        session.startedAt.month,
        session.startedAt.day,
      );
      grouped.putIfAbsent(day, () => <StudySession>[]).add(session);
    }
    return grouped;
  }
}

class _CalendarDayCard extends StatelessWidget {
  const _CalendarDayCard({
    required this.day,
    required this.total,
    required this.sessionCount,
  });

  final DateTime day;
  final Duration total;
  final int sessionCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFEDE3FF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: SizedBox(
                width: 64,
                height: 64,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text('${day.day}', style: theme.textTheme.titleLarge),
                    Text(_monthName(day.month), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                '$sessionCount oturum',
                style: theme.textTheme.titleMedium,
              ),
            ),
            Text(formatDuration(total), style: theme.textTheme.titleMedium),
          ],
        ),
      ),
    );
  }

  String _monthName(int month) {
    const months = <String>[
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ];
    return months[month - 1];
  }
}
