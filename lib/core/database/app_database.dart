import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

final class AppDatabase {
  AppDatabase._(this.instance);

  final Database instance;

  static Future<AppDatabase> open() async {
    final databaseDirectory = await getDatabasesPath();
    final database = await openDatabase(
      path.join(databaseDirectory, 'study_os.db'),
      version: 1,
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
              is_running INTEGER NOT NULL,
              FOREIGN KEY(category_id) REFERENCES categories(id)
                ON DELETE SET NULL
            )
          ''');

          final now = DateTime.now().millisecondsSinceEpoch;
          final seedCategories = <(String, String, int)>[
            ('system', 'Sistem Programlama', 0xFF3478F6),
            ('compiler', 'Compiler', 0xFF7C5CFC),
            ('python', 'Python', 0xFFF2B84B),
            ('esp32', 'ESP32', 0xFF2DAA79),
          ];
          for (final category in seedCategories) {
            await txn.insert('categories', <String, Object>{
              'id': category.$1,
              'name': category.$2,
              'color_value': category.$3,
              'created_at_ms': now,
            });
          }
        });
      },
    );
    return AppDatabase._(database);
  }
}
