import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/features/sessions/domain/daily_summary.dart';
import 'package:study_os/features/sessions/domain/study_category.dart';
import 'package:study_os/features/sessions/domain/study_repository.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

final dailyGoalProvider = StreamProvider<Duration>((ref) async* {
  final repository = ref.watch(studyRepositoryProvider);
  yield await repository.getDailyGoal();
  await for (final _ in repository.changes) {
    yield await repository.getDailyGoal();
  }
});

final categoriesProvider = StreamProvider<List<StudyCategory>>((ref) async* {
  final repository = ref.watch(studyRepositoryProvider);
  yield await repository.getCategories();
  await for (final _ in repository.changes) {
    yield await repository.getCategories();
  }
});

final todaySummaryProvider = StreamProvider<DailySummary>((ref) async* {
  final repository = ref.watch(studyRepositoryProvider);
  yield await repository.getDailySummary(DateTime.now());
  await for (final _ in repository.changes) {
    yield await repository.getDailySummary(DateTime.now());
  }
});

final sessionsProvider = StreamProvider<List<StudySession>>((ref) async* {
  final repository = ref.watch(studyRepositoryProvider);
  yield await repository.getSessions();
  await for (final _ in repository.changes) {
    yield await repository.getSessions();
  }
});
