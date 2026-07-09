import 'package:flutter/material.dart';
import 'package:study_os/app/theme.dart';
import 'package:study_os/features/shell/presentation/app_shell.dart';

class StudyOsApp extends StatelessWidget {
  const StudyOsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StudyOS',
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}
