import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/app/theme.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    final month = DateTime(DateTime.now().year, DateTime.now().month);
    return SafeArea(
      child: Stack(
        children: <Widget>[
          const ScenicStudyBackdrop(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Takvim', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  'Çalışma günlerini aylık takvim üzerinde takip et.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 18),
                const _CalendarSticker(),
                const SizedBox(height: 18),
                Expanded(
                  child: sessions.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) =>
                        const Center(child: Text('Takvim yüklenemedi.')),
                    data: (items) {
                      return _CalendarGrid(
                        month: month,
                        totalsByDay: _totalsByDay(items),
                        countsByDay: _countsByDay(items),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Map<DateTime, Duration> _totalsByDay(List<StudySession> sessions) {
    final totals = <DateTime, Duration>{};
    for (final session in sessions) {
      final day = _dayOnly(session.startedAt);
      totals[day] = (totals[day] ?? Duration.zero) + session.duration;
    }
    return totals;
  }

  Map<DateTime, int> _countsByDay(List<StudySession> sessions) {
    final counts = <DateTime, int>{};
    for (final session in sessions) {
      final day = _dayOnly(session.startedAt);
      counts[day] = (counts[day] ?? 0) + 1;
    }
    return counts;
  }

  DateTime _dayOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }
}

class _CalendarSticker extends StatelessWidget {
  const _CalendarSticker();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFBBD4FF)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: <Widget>[
            const _StickerIcon(icon: Icons.calendar_month_rounded),
            const SizedBox(width: 12),
            const _StickerIcon(icon: Icons.alarm_rounded),
            const SizedBox(width: 12),
            const _StickerIcon(icon: Icons.edit_rounded),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                'Her dolu gün, küçük bir sticker gibi ayın üzerinde parlasın.',
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StickerIcon extends StatelessWidget {
  const _StickerIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(18),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.10),
            offset: const Offset(0, 8),
            blurRadius: 18,
          ),
        ],
      ),
      child: SizedBox(
        width: 52,
        height: 52,
        child: Icon(icon, color: const Color(0xFF2563EB)),
      ),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.month,
    required this.totalsByDay,
    required this.countsByDay,
  });

  final DateTime month;
  final Map<DateTime, Duration> totalsByDay;
  final Map<DateTime, int> countsByDay;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month);
    final start = firstDay.subtract(Duration(days: firstDay.weekday - 1));
    final cells = List<DateTime>.generate(
      42,
      (index) => DateTime(start.year, start.month, start.day + index),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  '${_monthName(month.month)} ${month.year}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                Text(
                  'Pzt başlangıçlı',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: _weekdayLabels
                  .map(
                    (label) => Expanded(
                      child: Center(
                        child: Text(
                          label,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cells.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final day = cells[index];
                  final dayOnly = DateTime(day.year, day.month, day.day);
                  return _CalendarCell(
                    day: day,
                    inMonth: day.month == month.month,
                    total: totalsByDay[dayOnly] ?? Duration.zero,
                    sessionCount: countsByDay[dayOnly] ?? 0,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _weekdayLabels = <String>[
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  String _monthName(int month) {
    const months = <String>[
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    return months[month - 1];
  }
}

class _CalendarCell extends StatelessWidget {
  const _CalendarCell({
    required this.day,
    required this.inMonth,
    required this.total,
    required this.sessionCount,
  });

  final DateTime day;
  final bool inMonth;
  final Duration total;
  final int sessionCount;

  @override
  Widget build(BuildContext context) {
    final hasWork = total > Duration.zero;
    final isToday = _isSameDay(day, DateTime.now());
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: hasWork
            ? const Color(0xFFFFD166)
            : isToday
                ? const Color(0xFFEDE3FF)
                : const Color(0xFFFFFBF5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isToday
              ? theme.colorScheme.primary
              : const Color(0xFFE8DFD2),
          width: isToday ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  '${day.day}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: inMonth
                        ? const Color(0xFF202124)
                        : const Color(0xFFB1A79C),
                  ),
                ),
                const Spacer(),
                if (hasWork)
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 18,
                    color: Color(0xFF7C3AED),
                  ),
              ],
            ),
            const Spacer(),
            if (hasWork) ...[
              Text(
                formatDuration(total),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF202124),
                ),
              ),
              Text(
                '$sessionCount oturum',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}
