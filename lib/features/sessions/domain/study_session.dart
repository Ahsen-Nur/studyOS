import 'package:flutter/foundation.dart';
import 'package:study_os/features/sessions/domain/study_category.dart';

@immutable
final class StudySession {
  const StudySession({
    required this.id,
    required this.title,
    required this.note,
    required this.startedAt,
    required this.endedAt,
    required this.duration,
    required this.createdAt,
    this.category,
    this.targetDuration,
    this.focusLevel,
    this.energyLevel,
  });

  final String id;
  final StudyCategory? category;
  final String title;
  final String note;
  final DateTime startedAt;
  final DateTime endedAt;
  final Duration duration;
  final Duration? targetDuration;
  final int? focusLevel;
  final int? energyLevel;
  final DateTime createdAt;

  StudySession copyWith({
    StudyCategory? category,
    String? title,
    String? note,
    DateTime? startedAt,
    DateTime? endedAt,
    Duration? duration,
    Duration? targetDuration,
    int? focusLevel,
    int? energyLevel,
    DateTime? createdAt,
    bool clearCategory = false,
    bool clearTargetDuration = false,
  }) {
    return StudySession(
      id: id,
      category: clearCategory ? null : category ?? this.category,
      title: title ?? this.title,
      note: note ?? this.note,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      duration: duration ?? this.duration,
      targetDuration:
          clearTargetDuration ? null : targetDuration ?? this.targetDuration,
      focusLevel: focusLevel ?? this.focusLevel,
      energyLevel: energyLevel ?? this.energyLevel,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@immutable
final class SessionDraft {
  const SessionDraft({
    required this.sessionStartedAt,
    required this.accumulated,
    required this.isRunning,
    this.runningSince,
    this.categoryId,
    this.targetDuration,
    this.title = '',
    this.note = '',
  });

  final String? categoryId;
  final String title;
  final String note;
  final DateTime sessionStartedAt;
  final DateTime? runningSince;
  final Duration accumulated;
  final Duration? targetDuration;
  final bool isRunning;
}
