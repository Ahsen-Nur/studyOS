import 'package:flutter_test/flutter_test.dart';
import 'package:study_os/features/timer/application/focus_timer_state.dart';

void main() {
  final anchor = DateTime(2026, 7, 9, 10);

  test('running time is derived instead of incremented', () {
    final state = FocusTimerState(
      status: FocusTimerStatus.running,
      accumulated: const Duration(minutes: 10),
      displayedAt: anchor,
      sessionStartedAt: anchor,
      runningSince: anchor,
    );

    expect(
      state.elapsedAt(anchor.add(const Duration(minutes: 5, seconds: 12))),
      const Duration(minutes: 15, seconds: 12),
    );
  });

  test('paused time does not move', () {
    final state = FocusTimerState(
      status: FocusTimerStatus.paused,
      accumulated: const Duration(minutes: 23),
      displayedAt: anchor,
      sessionStartedAt: anchor,
    );

    expect(
      state.elapsedAt(anchor.add(const Duration(days: 1))),
      const Duration(minutes: 23),
    );
  });

  test('clock moving backwards cannot subtract work', () {
    final state = FocusTimerState(
      status: FocusTimerStatus.running,
      accumulated: const Duration(minutes: 8),
      displayedAt: anchor,
      sessionStartedAt: anchor,
      runningSince: anchor,
    );

    expect(
      state.elapsedAt(anchor.subtract(const Duration(minutes: 2))),
      const Duration(minutes: 8),
    );
  });
}
