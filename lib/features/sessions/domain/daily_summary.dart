import 'package:flutter/foundation.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

@immutable
final class DailySummary {
  const DailySummary({
    required this.total,
    required this.sessions,
  });

  static const empty = DailySummary(
    total: Duration.zero,
    sessions: <StudySession>[],
  );

  final Duration total;
  final List<StudySession> sessions;

  StudySession? get longest {
    if (sessions.isEmpty) return null;
    return sessions.reduce(
      (current, next) =>
          next.duration > current.duration ? next : current,
    );
  }
}
