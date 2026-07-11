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
    this.targetDuration,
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
        targetDuration = null,
        title = '',
        note = '';

  final FocusTimerStatus status;
  final Duration accumulated;
  final DateTime? displayedAt;
  final DateTime? sessionStartedAt;
  final DateTime? runningSince;
  final String? categoryId;
  final Duration? targetDuration;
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

  Duration? get displayedRemaining {
    final target = targetDuration;
    if (target == null) return null;
    final remaining = target - displayedElapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  double? get targetProgress {
    final target = targetDuration;
    if (target == null || target.inSeconds <= 0) return null;
    return (displayedElapsed.inSeconds / target.inSeconds)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  FocusTimerState copyWith({
    FocusTimerStatus? status,
    Duration? accumulated,
    DateTime? displayedAt,
    DateTime? sessionStartedAt,
    DateTime? runningSince,
    String? categoryId,
    Duration? targetDuration,
    String? title,
    String? note,
    bool clearRunningSince = false,
    bool clearTargetDuration = false,
  }) {
    return FocusTimerState(
      status: status ?? this.status,
      accumulated: accumulated ?? this.accumulated,
      displayedAt: displayedAt ?? this.displayedAt,
      sessionStartedAt: sessionStartedAt ?? this.sessionStartedAt,
      runningSince:
          clearRunningSince ? null : runningSince ?? this.runningSince,
      categoryId: categoryId ?? this.categoryId,
      targetDuration:
          clearTargetDuration ? null : targetDuration ?? this.targetDuration,
      title: title ?? this.title,
      note: note ?? this.note,
    );
  }
}
