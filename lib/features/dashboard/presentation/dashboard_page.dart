import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/app/theme.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/presentation/widgets/session_tile.dart';
import 'package:study_os/features/timer/application/focus_timer_controller.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({required this.onStart, super.key});

  final VoidCallback onStart;

  static const _dailyGoal = Duration(hours: 6);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(todaySummaryProvider);
    final timer = ref.watch(focusTimerProvider);

    return SafeArea(
      child: summary.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorView(
          onRetry: () => ref.invalidate(todaySummaryProvider),
        ),
        data: (value) {
          final liveTotal = value.total + timer.displayedElapsed;
          return Stack(
            children: <Widget>[
              const DecorativeBlob(),
              CustomScrollView(
                slivers: <Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
                    sliver: SliverToBoxAdapter(
                      child: _DashboardHeader(
                        total: liveTotal,
                        goal: _dailyGoal,
                        timerActive: timer.isActive,
                        onStart: onStart,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        'Bugünkü oturumlar',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  if (value.sessions.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptySessions(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                      sliver: SliverList.separated(
                        itemCount: value.sessions.length,
                        itemBuilder: (context, index) =>
                            SessionTile(session: value.sessions[index]),
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.total,
    required this.goal,
    required this.timerActive,
    required this.onStart,
  });

  final Duration total;
  final Duration goal;
  final bool timerActive;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rawProgress = total.inSeconds / goal.inSeconds;
    final progress = rawProgress.clamp(0.0, 1.0).toDouble();
    final remaining = goal - total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Bugünkü çalışma alanın', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          'Emeğini görünür kıl. Küçük oturumlar da birikir.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFFFFFFFF), Color(0xFFFFF1D8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: const Color(0xFFE8DFD2)),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('BUGÜN', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Text(
                  formatDuration(total, showSeconds: true),
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text('%${(rawProgress * 100).round()} tamamlandı'),
                    Text(
                      remaining.isNegative
                          ? 'Hedef aşıldı'
                          : '${formatDuration(remaining)} kaldı',
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onStart,
                    icon: Icon(
                      timerActive ? Icons.timer_rounded : Icons.play_arrow,
                    ),
                    label: Text(
                      timerActive ? 'Oturuma dön' : 'Çalışmaya başla',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptySessions extends StatelessWidget {
  const _EmptySessions();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'Henüz kayıt yok. Küçük bir başlangıç da başlangıçtır.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton.tonalIcon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: const Text('Tekrar dene'),
      ),
    );
  }
}
