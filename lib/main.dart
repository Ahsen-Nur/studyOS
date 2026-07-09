import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/app/app.dart';
import 'package:study_os/core/database/app_database.dart';
import 'package:study_os/features/sessions/data/sqlite_study_repository.dart';
import 'package:study_os/features/sessions/domain/study_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = await AppDatabase.open();
  final repository = SqliteStudyRepository(database);

  runApp(
    ProviderScope(
      overrides: [
        studyRepositoryProvider.overrideWithValue(repository),
      ],
      child: const StudyOsApp(),
    ),
  );
}
