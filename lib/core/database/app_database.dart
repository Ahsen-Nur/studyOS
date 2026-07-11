import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

final class AppDatabase {
  AppDatabase._(this.instance);

  final Database instance;

  static Future<AppDatabase> open() async {
    final databaseDirectory = await getDatabasesPath();
    final database = await openDatabase(
      path.join(databaseDirectory, 'study_os.db'),
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await db.execute('PRAGMA journal_mode = WAL');
        await db.execute('PRAGMA synchronous = NORMAL');
      },
      onCreate: (db, version) async {
        await db.transaction((txn) async {
          await txn.execute('''
            CREATE TABLE categories (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL UNIQUE,
              color_value INTEGER NOT NULL,
              created_at_ms INTEGER NOT NULL
            )
          ''');
          await txn.execute('''
            CREATE TABLE study_sessions (
              id TEXT PRIMARY KEY,
              category_id TEXT,
              title TEXT NOT NULL DEFAULT '',
              note TEXT NOT NULL DEFAULT '',
              start_at_ms INTEGER NOT NULL,
              end_at_ms INTEGER NOT NULL,
              duration_seconds INTEGER NOT NULL CHECK(duration_seconds >= 0),
              target_duration_seconds INTEGER,
              focus_level INTEGER,
              energy_level INTEGER,
              created_at_ms INTEGER NOT NULL,
              FOREIGN KEY(category_id) REFERENCES categories(id)
                ON DELETE SET NULL
            )
          ''');
          await txn.execute('''
            CREATE INDEX idx_sessions_start
            ON study_sessions(start_at_ms DESC)
          ''');
          await txn.execute('''
            CREATE INDEX idx_sessions_category_start
            ON study_sessions(category_id, start_at_ms DESC)
          ''');
          await txn.execute('''
            CREATE TABLE active_session (
              singleton_id INTEGER PRIMARY KEY CHECK(singleton_id = 1),
              category_id TEXT,
              title TEXT NOT NULL DEFAULT '',
              note TEXT NOT NULL DEFAULT '',
              started_at_ms INTEGER NOT NULL,
              running_since_ms INTEGER,
              accumulated_seconds INTEGER NOT NULL,
              target_duration_seconds INTEGER,
              is_running INTEGER NOT NULL,
              FOREIGN KEY(category_id) REFERENCES categories(id)
                ON DELETE SET NULL
            )
          ''');
        });
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.transaction((txn) async {
            await txn.execute(
              'ALTER TABLE study_sessions ADD COLUMN target_duration_seconds INTEGER',
            );
            await txn.execute(
              'ALTER TABLE active_session ADD COLUMN target_duration_seconds INTEGER',
            );
            await txn.delete(
              'categories',
              where: 'id IN (?, ?, ?, ?)',
              whereArgs: <Object>['system', 'compiler', 'python', 'esp32'],
            );
          });
        }
      },
    );
    return AppDatabase._(database);
  }
}
