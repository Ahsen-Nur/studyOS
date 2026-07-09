import 'dart:async';

import 'package:sqflite/sqflite.dart';
import 'package:study_os/core/database/app_database.dart';
import 'package:study_os/features/sessions/domain/daily_summary.dart';
import 'package:study_os/features/sessions/domain/study_category.dart';
import 'package:study_os/features/sessions/domain/study_repository.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

final class SqliteStudyRepository implements StudyRepository {
  SqliteStudyRepository(this._database);

  final AppDatabase _database;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Database get _db => _database.instance;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<StudyCategory>> getCategories() async {
    final rows = await _db.query('categories', orderBy: 'name COLLATE NOCASE');
    return rows.map(_categoryFromRow).toList(growable: false);
  }

  @override
  Future<List<StudySession>> getSessions({
    DateTime? from,
    DateTime? until,
  }) async {
    final clauses = <String>[];
    final arguments = <Object>[];
    if (from != null) {
      clauses.add('s.start_at_ms >= ?');
      arguments.add(from.millisecondsSinceEpoch);
    }
    if (until != null) {
      clauses.add('s.start_at_ms < ?');
      arguments.add(until.millisecondsSinceEpoch);
    }

    final rows = await _db.rawQuery(
      '''
        SELECT
          s.*,
          c.id AS category_join_id,
          c.name AS category_name,
          c.color_value AS category_color
        FROM study_sessions s
        LEFT JOIN categories c ON c.id = s.category_id
        ${clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}'}
        ORDER BY s.start_at_ms DESC
      ''',
      arguments,
    );
    return rows.map(_sessionFromRow).toList(growable: false);
  }

  @override
  Future<DailySummary> getDailySummary(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final sessions = await getSessions(
      from: start,
      until: DateTime(start.year, start.month, start.day + 1),
    );
    final totalSeconds = sessions.fold<int>(
      0,
      (sum, session) => sum + session.duration.inSeconds,
    );
    return DailySummary(
      total: Duration(seconds: totalSeconds),
      sessions: sessions,
    );
  }

  @override
  Future<void> saveSession(StudySession session) async {
    await _db.insert(
      'study_sessions',
      <String, Object?>{
        'id': session.id,
        'category_id': session.category?.id,
        'title': session.title.trim(),
        'note': session.note.trim(),
        'start_at_ms': session.startedAt.millisecondsSinceEpoch,
        'end_at_ms': session.endedAt.millisecondsSinceEpoch,
        'duration_seconds': session.duration.inSeconds,
        'focus_level': session.focusLevel,
        'energy_level': session.energyLevel,
        'created_at_ms': session.createdAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    _changes.add(null);
  }

  @override
  Future<SessionDraft?> getActiveDraft() async {
    final rows = await _db.query(
      'active_session',
      where: 'singleton_id = 1',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    return SessionDraft(
      categoryId: row['category_id'] as String?,
      title: row['title']! as String,
      note: row['note']! as String,
      sessionStartedAt: DateTime.fromMillisecondsSinceEpoch(
        row['started_at_ms']! as int,
      ),
      runningSince: row['running_since_ms'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              row['running_since_ms']! as int,
            ),
      accumulated: Duration(
        seconds: row['accumulated_seconds']! as int,
      ),
      isRunning: (row['is_running']! as int) == 1,
    );
  }

  @override
  Future<void> saveActiveDraft(SessionDraft draft) {
    return _db.insert(
      'active_session',
      <String, Object?>{
        'singleton_id': 1,
        'category_id': draft.categoryId,
        'title': draft.title,
        'note': draft.note,
        'started_at_ms': draft.sessionStartedAt.millisecondsSinceEpoch,
        'running_since_ms': draft.runningSince?.millisecondsSinceEpoch,
        'accumulated_seconds': draft.accumulated.inSeconds,
        'is_running': draft.isRunning ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> clearActiveDraft() async {
    await _db.delete('active_session', where: 'singleton_id = 1');
  }

  StudyCategory _categoryFromRow(Map<String, Object?> row) {
    return StudyCategory(
      id: row['id']! as String,
      name: row['name']! as String,
      colorValue: row['color_value']! as int,
    );
  }

  StudySession _sessionFromRow(Map<String, Object?> row) {
    final categoryId = row['category_join_id'] as String?;
    return StudySession(
      id: row['id']! as String,
      category: categoryId == null
          ? null
          : StudyCategory(
              id: categoryId,
              name: row['category_name']! as String,
              colorValue: row['category_color']! as int,
            ),
      title: row['title']! as String,
      note: row['note']! as String,
      startedAt: DateTime.fromMillisecondsSinceEpoch(
        row['start_at_ms']! as int,
      ),
      endedAt: DateTime.fromMillisecondsSinceEpoch(
        row['end_at_ms']! as int,
      ),
      duration: Duration(seconds: row['duration_seconds']! as int),
      focusLevel: row['focus_level'] as int?,
      energyLevel: row['energy_level'] as int?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row['created_at_ms']! as int,
      ),
    );
  }
}
