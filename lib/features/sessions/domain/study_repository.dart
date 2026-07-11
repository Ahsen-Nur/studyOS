import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/features/sessions/domain/daily_summary.dart';
import 'package:study_os/features/sessions/domain/study_category.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

abstract interface class StudyRepository {
  Future<List<StudyCategory>> getCategories();

  Future<List<StudySession>> getSessions({
    DateTime? from,
    DateTime? until,
  });

  Future<DailySummary> getDailySummary(DateTime day);

  Stream<void> get changes;

  Future<Duration> getDailyGoal();

  Future<void> saveDailyGoal(Duration goal);

  Future<void> saveSession(StudySession session);

  Future<void> updateSession(StudySession session);

  Future<void> deleteSession(String id);

  Future<StudyCategory> createCategory(String name);

  Future<void> deleteCategory(String id);

  Future<SessionDraft?> getActiveDraft();

  Future<void> saveActiveDraft(SessionDraft draft);

  Future<void> clearActiveDraft();
}

final studyRepositoryProvider = Provider<StudyRepository>(
  (ref) => throw StateError('StudyRepository override edilmedi.'),
);
