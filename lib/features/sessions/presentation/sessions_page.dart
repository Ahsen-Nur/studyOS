import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/app/theme.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/presentation/widgets/session_tile.dart';

class SessionsPage extends ConsumerWidget {
  const SessionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    return SafeArea(
      child: Stack(
        children: <Widget>[
          const ScenicStudyBackdrop(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Çalışma geçmişi',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'Bugüne kadar biriken emeğin burada canlı bir iz bırakır.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: sessions.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) => const Center(
                      child: Text('Oturumlar yüklenemedi.'),
                    ),
                    data: (items) => items.isEmpty
                        ? const Center(child: Text('Henüz oturum kaydı yok.'))
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 32),
                            itemCount: items.length,
                            itemBuilder: (context, index) =>
                                SessionTile(session: items[index]),
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
