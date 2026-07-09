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
  final int? focusLevel;
  final int? energyLevel;
  final DateTime createdAt;
}

@immutable
final class SessionDraft {
  const SessionDraft({
    required this.sessionStartedAt,
    required this.accumulated,
    required this.isRunning,
    this.runningSince,
    this.categoryId,
    this.title = '',
    this.note = '',
  });

  final String? categoryId;
  final String title;
  final String note;
  final DateTime sessionStartedAt;
  final DateTime? runningSince;
  final Duration accumulated;
  final bool isRunning;
}
