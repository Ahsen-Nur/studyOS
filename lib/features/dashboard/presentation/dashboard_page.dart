import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/app/theme.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/domain/study_repository.dart';
import 'package:study_os/features/sessions/presentation/widgets/session_tile.dart';
import 'package:study_os/features/timer/application/focus_timer_controller.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({required this.onStart, super.key});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(todaySummaryProvider);
    final timer = ref.watch(focusTimerProvider);
    final goal = ref.watch(dailyGoalProvider).value ?? const Duration(hours: 6);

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
              const ScenicStudyBackdrop(),
              CustomScrollView(
                slivers: <Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
                    sliver: SliverToBoxAdapter(
                      child: _DashboardHeader(
                        total: liveTotal,
                        goal: goal,
                        timerActive: timer.isActive,
                        onStart: onStart,
                        onEditGoal: () => _editDailyGoal(
                          context,
                          ref,
                          goal,
                        ),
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
    required this.onEditGoal,
  });

  final Duration total;
  final Duration goal;
  final bool timerActive;
  final VoidCallback onStart;
  final VoidCallback onEditGoal;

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
        const SizedBox(height: 14),
        const _MotivationNote(),
        const SizedBox(height: 24),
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
                Row(
                  children: <Widget>[
                    Text('BUGÜN', style: theme.textTheme.labelLarge),
                    const Spacer(),
                    FilledButton.tonalIcon(
                      onPressed: onEditGoal,
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: Text('Hedef: ${formatDuration(goal)}'),
                    ),
                  ],
                ),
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

class _MotivationNote extends StatelessWidget {
  const _MotivationNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3B0),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE8C65D)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.08),
            offset: const Offset(0, 14),
            blurRadius: 28,
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: 22,
            top: 16,
            child: Icon(
              Icons.star_rounded,
              color: const Color(0xFFFF8A5B).withValues(alpha: 0.9),
              size: 34,
            ),
          ),
          Positioned(
            left: 24,
            bottom: 14,
            child: Icon(
              Icons.local_florist_rounded,
              color: const Color(0xFF2DAA79).withValues(alpha: 0.9),
              size: 28,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 72, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Emeğini görünür kıl.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 30,
                    color: const Color(0xFF7C3AED),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Başlamak için mükemmel olman gerekmiyor; bugün attığın küçük adım da kayıt altında.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF31291F),
                    height: 1.35,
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

Future<void> _editDailyGoal(
  BuildContext context,
  WidgetRef ref,
  Duration currentGoal,
) async {
  final controller = TextEditingController(
    text: currentGoal.inMinutes.toString(),
  );
  final minutes = await showDialog<int>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Günlük hedef'),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Hedef süresi',
          suffixText: 'dk',
          helperText: 'Örn. 120, 240 veya 360',
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () {
            final parsed = int.tryParse(controller.text.trim());
            if (parsed == null || parsed < 15) return;
            Navigator.pop(context, parsed);
          },
          child: const Text('Kaydet'),
        ),
      ],
    ),
  );
  controller.dispose();
  if (minutes == null || !context.mounted) return;
  await ref
      .read(studyRepositoryProvider)
      .saveDailyGoal(Duration(minutes: minutes));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Günlük hedef ${formatDuration(Duration(minutes: minutes))} oldu.')),
  );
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
