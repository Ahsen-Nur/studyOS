import 'package:flutter/foundation.dart';

enum FocusTimerStatus { idle, running, paused }

@immutable
final class FocusTimerState {
  const FocusTimerState({
    required this.status,
    required this.accumulated,
    required this.displayedAt,
    this.sessionStartedAt,
    this.runningSince,
    this.categoryId,
    this.title = '',
    this.note = '',
  });

  const FocusTimerState.idle()
      : status = FocusTimerStatus.idle,
        accumulated = Duration.zero,
        displayedAt = null,
        sessionStartedAt = null,
        runningSince = null,
        categoryId = null,
        title = '',
        note = '';

  final FocusTimerStatus status;
  final Duration accumulated;
  final DateTime? displayedAt;
  final DateTime? sessionStartedAt;
  final DateTime? runningSince;
  final String? categoryId;
  final String title;
  final String note;

  bool get isActive => status != FocusTimerStatus.idle;
  bool get isRunning => status == FocusTimerStatus.running;

  Duration elapsedAt(DateTime now) {
    final anchor = runningSince;
    if (!isRunning || anchor == null) return accumulated;
    final live = now.difference(anchor);
    return accumulated + (live.isNegative ? Duration.zero : live);
  }

  Duration get displayedElapsed => elapsedAt(displayedAt ?? DateTime.now());

  FocusTimerState copyWith({
    FocusTimerStatus? status,
    Duration? accumulated,
    DateTime? displayedAt,
    DateTime? sessionStartedAt,
    DateTime? runningSince,
    String? categoryId,
    String? title,
    String? note,
    bool clearRunningSince = false,
  }) {
    return FocusTimerState(
      status: status ?? this.status,
      accumulated: accumulated ?? this.accumulated,
      displayedAt: displayedAt ?? this.displayedAt,
      sessionStartedAt: sessionStartedAt ?? this.sessionStartedAt,
      runningSince:
          clearRunningSince ? null : runningSince ?? this.runningSince,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      note: note ?? this.note,
    );
  }
}
