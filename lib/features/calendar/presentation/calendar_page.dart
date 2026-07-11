import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/app/theme.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(sessionsProvider);
    return SafeArea(
      child: Stack(
        children: <Widget>[
          const ScenicStudyBackdrop(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Takvim',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'Aylar ve yıllar arasında gezin; çalışma izlerini takvimde gör.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: sessions.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) =>
                        const Center(child: Text('Takvim yüklenemedi.')),
                    data: (items) {
                      return _CalendarGrid(
                        month: _visibleMonth,
                        totalsByDay: _totalsByDay(items),
                        countsByDay: _countsByDay(items),
                        onPreviousMonth: () => _shiftMonth(-1),
                        onNextMonth: () => _shiftMonth(1),
                        onPreviousYear: () => _shiftMonth(-12),
                        onNextYear: () => _shiftMonth(12),
                        onToday: _showCurrentMonth,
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

  void _shiftMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  void _showCurrentMonth() {
    final now = DateTime.now();
    setState(() => _visibleMonth = DateTime(now.year, now.month));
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

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.month,
    required this.totalsByDay,
    required this.countsByDay,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onPreviousYear,
    required this.onNextYear,
    required this.onToday,
  });

  final DateTime month;
  final Map<DateTime, Duration> totalsByDay;
  final Map<DateTime, int> countsByDay;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onPreviousYear;
  final VoidCallback onNextYear;
  final VoidCallback onToday;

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
            _CalendarToolbar(
              month: month,
              onPreviousMonth: onPreviousMonth,
              onNextMonth: onNextMonth,
              onPreviousYear: onPreviousYear,
              onNextYear: onNextYear,
              onToday: onToday,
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
}

class _CalendarToolbar extends StatelessWidget {
  const _CalendarToolbar({
    required this.month,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onPreviousYear,
    required this.onNextYear,
    required this.onToday,
  });

  final DateTime month;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onPreviousYear;
  final VoidCallback onNextYear;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(
          '${_monthName(month.month)} ${month.year}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Önceki yıl',
          onPressed: onPreviousYear,
          icon: const Icon(Icons.keyboard_double_arrow_left_rounded),
        ),
        IconButton.filledTonal(
          tooltip: 'Önceki ay',
          onPressed: onPreviousMonth,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        IconButton.filledTonal(
          tooltip: 'Sonraki ay',
          onPressed: onNextMonth,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
        IconButton.filledTonal(
          tooltip: 'Sonraki yıl',
          onPressed: onNextYear,
          icon: const Icon(Icons.keyboard_double_arrow_right_rounded),
        ),
        TextButton.icon(
          onPressed: onToday,
          icon: const Icon(Icons.today_rounded),
          label: const Text('Bugün'),
        ),
      ],
    );
  }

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
          color: isToday ? theme.colorScheme.primary : const Color(0xFFE8DFD2),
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
