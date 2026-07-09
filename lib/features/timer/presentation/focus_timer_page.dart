import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/domain/study_category.dart';
import 'package:study_os/features/timer/application/focus_timer_controller.dart';
import 'package:study_os/features/timer/application/focus_timer_state.dart';

class FocusTimerPage extends ConsumerStatefulWidget {
  const FocusTimerPage({super.key});

  @override
  ConsumerState<FocusTimerPage> createState() => _FocusTimerPageState();
}

class _FocusTimerPageState extends ConsumerState<FocusTimerPage> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  Timer? _checkpointDebounce;

  @override
  void dispose() {
    _checkpointDebounce?.cancel();
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(focusTimerProvider);
    final categories = ref.watch(categoriesProvider).value ?? <StudyCategory>[];
    if (timer.isActive) _syncText(timer);

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: timer.isActive
                ? _buildActive(context, timer, categories)
                : _buildIdle(context, categories),
          ),
        ),
      ),
    );
  }

  Widget _buildIdle(
    BuildContext context,
    List<StudyCategory> categories,
  ) {
    final controller = ref.read(focusTimerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Icon(
          Icons.center_focus_strong_rounded,
          size: 54,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 18),
        Text(
          'Yeni odak oturumu',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Formu kusursuz doldurman gerekmiyor. Başlamak yeter.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 32),
        DropdownButtonFormField<String?>(
          initialValue: null,
          decoration: const InputDecoration(
            labelText: 'Konu (isteğe bağlı)',
            prefixIcon: Icon(Icons.folder_outlined),
          ),
          items: <DropdownMenuItem<String?>>[
            const DropdownMenuItem<String?>(
              child: Text('Kategorisiz'),
            ),
            ...categories.map(
              (category) => DropdownMenuItem<String?>(
                value: category.id,
                child: Text(category.name),
              ),
            ),
          ],
          onChanged: controller.updateCategory,
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _titleController,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Bu oturumdaki hedefin',
            prefixIcon: Icon(Icons.flag_outlined),
          ),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: () => controller.start(
            title: _titleController.text,
          ),
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Text('Çalışmaya başla'),
          ),
        ),
      ],
    );
  }

  Widget _buildActive(
    BuildContext context,
    FocusTimerState timer,
    List<StudyCategory> categories,
  ) {
    final controller = ref.read(focusTimerProvider.notifier);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          timer.isRunning ? 'ODAK OTURUMU' : 'DURAKLATILDI',
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          formatDuration(timer.displayedElapsed, showSeconds: true),
          textAlign: TextAlign.center,
          style: theme.textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const <FontFeature>[
              FontFeature.tabularFigures(),
            ],
          ),
        ),
        const SizedBox(height: 30),
        DropdownButtonFormField<String?>(
          key: ValueKey(timer.categoryId),
          initialValue: timer.categoryId,
          decoration: const InputDecoration(
            labelText: 'Konu',
            prefixIcon: Icon(Icons.folder_outlined),
          ),
          items: <DropdownMenuItem<String?>>[
            const DropdownMenuItem<String?>(
              child: Text('Kategorisiz'),
            ),
            ...categories.map(
              (category) => DropdownMenuItem<String?>(
                value: category.id,
                child: Text(category.name),
              ),
            ),
          ],
          onChanged: controller.updateCategory,
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _titleController,
          onChanged: (value) {
            controller.updateTitle(value);
            _scheduleCheckpoint();
          },
          decoration: const InputDecoration(
            labelText: 'Hedef',
            prefixIcon: Icon(Icons.flag_outlined),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _noteController,
          minLines: 3,
          maxLines: 5,
          onChanged: (value) {
            controller.updateNote(value);
            _scheduleCheckpoint();
          },
          decoration: const InputDecoration(
            labelText: 'Şu an ne yapıyorsun?',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: <Widget>[
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: timer.isRunning
                    ? controller.pause
                    : controller.resume,
                icon: Icon(
                  timer.isRunning ? Icons.pause : Icons.play_arrow,
                ),
                label: Text(timer.isRunning ? 'Duraklat' : 'Devam et'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _finish(context),
                icon: const Icon(Icons.stop_rounded),
                label: const Text('Bitir'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => _confirmDiscard(context),
          child: const Text('Oturumu iptal et'),
        ),
      ],
    );
  }

  void _syncText(FocusTimerState timer) {
    if (_titleController.text != timer.title) {
      _titleController.text = timer.title;
    }
    if (_noteController.text != timer.note) {
      _noteController.text = timer.note;
    }
  }

  void _scheduleCheckpoint() {
    _checkpointDebounce?.cancel();
    _checkpointDebounce = Timer(const Duration(milliseconds: 700), () {
      unawaited(ref.read(focusTimerProvider.notifier).checkpointText());
    });
  }

  Future<void> _finish(BuildContext context) async {
    final focusLevel = await showDialog<int>(
      context: context,
      builder: (context) => const _FocusDialog(),
    );
    if (focusLevel == null || !mounted) return;
    final session = await ref
        .read(focusTimerProvider.notifier)
        .finish(focusLevel: focusLevel);
    if (!mounted || session == null) return;
    _titleController.clear();
    _noteController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${formatDuration(session.duration)} çalışma kaydedildi.',
        ),
      ),
    );
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Oturum iptal edilsin mi?'),
        content: const Text('Geçen süre çalışma geçmişine eklenmeyecek.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('İptal et'),
          ),
        ],
      ),
    );
    if (approved != true) return;
    await ref.read(focusTimerProvider.notifier).discard();
    _titleController.clear();
    _noteController.clear();
  }
}

class _FocusDialog extends StatefulWidget {
  const _FocusDialog();

  @override
  State<_FocusDialog> createState() => _FocusDialogState();
}

class _FocusDialogState extends State<_FocusDialog> {
  int _focus = 3;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Oturum tamamlandı'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Odak kaliten nasıldı?'),
          const SizedBox(height: 14),
          SegmentedButton<int>(
            segments: const <ButtonSegment<int>>[
              ButtonSegment<int>(value: 2, label: Text('Orta')),
              ButtonSegment<int>(value: 3, label: Text('İyi')),
              ButtonSegment<int>(value: 4, label: Text('Çok iyi')),
            ],
            selected: <int>{_focus},
            onSelectionChanged: (value) {
              setState(() => _focus = value.single);
            },
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Geri'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _focus),
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}
