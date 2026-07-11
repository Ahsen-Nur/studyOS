import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/features/sessions/domain/study_category.dart';
import 'package:study_os/features/sessions/domain/study_repository.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';
import 'package:study_os/features/timer/application/focus_timer_state.dart';
import 'package:uuid/uuid.dart';

final focusTimerProvider =
    NotifierProvider<FocusTimerController, FocusTimerState>(
  FocusTimerController.new,
);

final class FocusTimerController extends Notifier<FocusTimerState> {
  Timer? _ticker;

  StudyRepository get _repository => ref.read(studyRepositoryProvider);

  @override
  FocusTimerState build() {
    ref.onDispose(_cancelTicker);
    unawaited(_restore());
    return const FocusTimerState.idle();
  }

  Future<void> _restore() async {
    final draft = await _repository.getActiveDraft();
    if (draft == null || !ref.mounted) return;
    final now = clock.now();
    state = FocusTimerState(
      status: draft.isRunning
          ? FocusTimerStatus.running
          : FocusTimerStatus.paused,
      accumulated: draft.accumulated,
      displayedAt: now,
      sessionStartedAt: draft.sessionStartedAt,
      runningSince: draft.runningSince,
      categoryId: draft.categoryId,
      targetDuration: draft.targetDuration,
      title: draft.title,
      note: draft.note,
    );
    if (draft.isRunning) _startTicker();
  }

  Future<void> start({
    String? categoryId,
    Duration? targetDuration,
    String title = '',
  }) async {
    if (state.isActive) return;
    final now = clock.now();
    state = FocusTimerState(
      status: FocusTimerStatus.running,
      accumulated: Duration.zero,
      displayedAt: now,
      sessionStartedAt: now,
      runningSince: now,
      categoryId: categoryId ?? state.categoryId,
      targetDuration: targetDuration,
      title: title,
    );
    _startTicker();
    await _checkpoint();
  }

  Future<void> pause() async {
    if (!state.isRunning) return;
    final now = clock.now();
    state = state.copyWith(
      status: FocusTimerStatus.paused,
      accumulated: state.elapsedAt(now),
      displayedAt: now,
      clearRunningSince: true,
    );
    _cancelTicker();
    await _checkpoint();
  }

  Future<void> resume() async {
    if (state.status != FocusTimerStatus.paused) return;
    final now = clock.now();
    state = state.copyWith(
      status: FocusTimerStatus.running,
      runningSince: now,
      displayedAt: now,
    );
    _startTicker();
    await _checkpoint();
  }

  Future<StudySession?> finish({
    int? focusLevel,
    int? energyLevel,
  }) async {
    if (!state.isActive) return null;
    final now = clock.now();
    final elapsed = state.elapsedAt(now);
    final categories = await _repository.getCategories();
    StudyCategory? category;
    for (final candidate in categories) {
      if (candidate.id == state.categoryId) category = candidate;
    }
    final session = StudySession(
      id: const Uuid().v7(),
      category: category,
      title: state.title,
      note: state.note,
      startedAt: state.sessionStartedAt ?? now.subtract(elapsed),
      endedAt: now,
      duration: elapsed,
      focusLevel: focusLevel,
      energyLevel: energyLevel,
      targetDuration: state.targetDuration,
      createdAt: now,
    );

    _cancelTicker();
    await _repository.saveSession(session);
    await _repository.clearActiveDraft();
    state = const FocusTimerState.idle();
    return session;
  }

  Future<void> discard() async {
    _cancelTicker();
    await _repository.clearActiveDraft();
    state = const FocusTimerState.idle();
  }

  void updateCategory(String? categoryId) {
    state = FocusTimerState(
      status: state.status,
      accumulated: state.accumulated,
      displayedAt: state.displayedAt,
      sessionStartedAt: state.sessionStartedAt,
      runningSince: state.runningSince,
      categoryId: categoryId,
      targetDuration: state.targetDuration,
      title: state.title,
      note: state.note,
    );
    unawaited(_checkpoint());
  }

  void updateTitle(String value) {
    state = state.copyWith(title: value);
  }

  void updateNote(String value) {
    state = state.copyWith(note: value);
  }

  Future<void> checkpointText() => _checkpoint();

  void setForeground(bool isForeground) {
    if (!state.isRunning) return;
    if (isForeground) {
      state = state.copyWith(displayedAt: clock.now());
      _startTicker();
    } else {
      _cancelTicker();
      unawaited(_checkpoint());
    }
  }

  void _startTicker() {
    _cancelTicker();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(displayedAt: clock.now());
    });
  }

  void _cancelTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> _checkpoint() async {
    if (!state.isActive) return;
    await _repository.saveActiveDraft(
      SessionDraft(
        categoryId: state.categoryId,
        title: state.title,
        note: state.note,
        sessionStartedAt: state.sessionStartedAt ?? clock.now(),
        runningSince: state.runningSince,
        accumulated: state.accumulated,
        targetDuration: state.targetDuration,
        isRunning: state.isRunning,
      ),
    );
  }
}
