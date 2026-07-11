import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/domain/study_category.dart';
import 'package:study_os/features/sessions/domain/study_repository.dart';
import 'package:study_os/features/timer/application/focus_timer_controller.dart';
import 'package:study_os/features/timer/application/focus_timer_state.dart';

class FocusTimerPage extends ConsumerStatefulWidget {
  const FocusTimerPage({super.key});

  @override
  ConsumerState<FocusTimerPage> createState() => _FocusTimerPageState();
}

class _FocusTimerPageState extends ConsumerState<FocusTimerPage> {
  final _titleController = TextEditingController();
  final _customMinutesController = TextEditingController(text: '60');
  String? _selectedCategoryId;
  Duration? _selectedTarget;

  @override
  void dispose() {
    _titleController.dispose();
    _customMinutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(focusTimerProvider);
    final categories = ref.watch(categoriesProvider).value ?? <StudyCategory>[];

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: timer.isActive
                ? _ActiveTimerPanel(timer: timer)
                : _IdleTimerPanel(
                    categories: categories,
                    selectedCategoryId: _selectedCategoryId,
                    selectedTarget: _selectedTarget,
                    titleController: _titleController,
                    customMinutesController: _customMinutesController,
                    onCategoryChanged: (value) {
                      setState(() => _selectedCategoryId = value);
                    },
                    onTargetChanged: (value) {
                      setState(() => _selectedTarget = value);
                    },
                    onCreateCategory: _createCategory,
                    onDeleteCategory: _deleteSelectedCategory,
                    onStart: _start,
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _start() async {
    final customTarget = _selectedTarget == _customTargetMarker
        ? _readCustomDuration()
        : _selectedTarget;
    await ref.read(focusTimerProvider.notifier).start(
          categoryId: _selectedCategoryId,
          targetDuration: customTarget,
          title: _titleController.text,
        );
  }

  Duration? _readCustomDuration() {
    final minutes = int.tryParse(_customMinutesController.text.trim());
    if (minutes == null || minutes <= 0) return const Duration(hours: 1);
    return Duration(minutes: minutes);
  }

  Future<void> _createCategory() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const _CategoryNameDialog(),
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    try {
      final category = await ref.read(studyRepositoryProvider).createCategory(
            name.trim(),
          );
      setState(() => _selectedCategoryId = category.id);
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori eklenemedi. Adı benzersiz olmalı.')),
      );
    }
  }

  Future<void> _deleteSelectedCategory() async {
    final id = _selectedCategoryId;
    if (id == null) return;
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kategori silinsin mi?'),
        content: const Text(
          'Bu kategori silinirse eski oturumlar kategorisiz görünür.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (approved != true || !mounted) return;
    await ref.read(studyRepositoryProvider).deleteCategory(id);
    if (mounted) setState(() => _selectedCategoryId = null);
  }
}

const _customTargetMarker = Duration(microseconds: 1);

class _IdleTimerPanel extends StatelessWidget {
  const _IdleTimerPanel({
    required this.categories,
    required this.selectedCategoryId,
    required this.selectedTarget,
    required this.titleController,
    required this.customMinutesController,
    required this.onCategoryChanged,
    required this.onTargetChanged,
    required this.onCreateCategory,
    required this.onDeleteCategory,
    required this.onStart,
  });

  final List<StudyCategory> categories;
  final String? selectedCategoryId;
  final Duration? selectedTarget;
  final TextEditingController titleController;
  final TextEditingController customMinutesController;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<Duration?> onTargetChanged;
  final VoidCallback onCreateCategory;
  final VoidCallback onDeleteCategory;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _FocusHero(),
            const SizedBox(height: 28),
            _FieldLabel(
              label: 'Konu',
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: selectedCategoryId,
                      decoration: const InputDecoration(
                        hintText: 'Kategorisiz',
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
                      onChanged: onCategoryChanged,
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    tooltip: 'Kategori ekle',
                    onPressed: onCreateCategory,
                    icon: const Icon(Icons.add_rounded),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Seçili kategoriyi sil',
                    onPressed: selectedCategoryId == null
                        ? null
                        : onDeleteCategory,
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _FieldLabel(
              label: 'Bu oturumdaki hedefin',
              child: TextField(
                controller: titleController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  hintText: 'Örn. Veri yapıları notlarını bitir',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
              ),
            ),
            const SizedBox(height: 18),
            _TargetPicker(
              selectedTarget: selectedTarget,
              customMinutesController: customMinutesController,
              onChanged: onTargetChanged,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Çalışmaya başla'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FocusHero extends StatelessWidget {
  const _FocusHero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFFFFD166), Color(0xFFEF476F)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const SizedBox(
            width: 58,
            height: 58,
            child: Icon(Icons.center_focus_strong_rounded, color: Colors.white),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Yeni odak oturumu',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Süreyi seç, hedefini yaz, kalanını sayaç halletsin.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }
}

class _TargetPicker extends StatelessWidget {
  const _TargetPicker({
    required this.selectedTarget,
    required this.customMinutesController,
    required this.onChanged,
  });

  final Duration? selectedTarget;
  final TextEditingController customMinutesController;
  final ValueChanged<Duration?> onChanged;

  @override
  Widget build(BuildContext context) {
    return _FieldLabel(
      label: 'Sayaç modu',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SegmentedButton<Duration?>(
            showSelectedIcon: false,
            segments: const <ButtonSegment<Duration?>>[
              ButtonSegment<Duration?>(
                value: null,
                label: Text('Kronometre'),
              ),
              ButtonSegment<Duration?>(
                value: Duration(minutes: 25),
                label: Text('25 dk'),
              ),
              ButtonSegment<Duration?>(
                value: Duration(minutes: 50),
                label: Text('50 dk'),
              ),
              ButtonSegment<Duration?>(
                value: Duration(hours: 1),
                label: Text('1 sa'),
              ),
              ButtonSegment<Duration?>(
                value: _customTargetMarker,
                label: Text('Özel'),
              ),
            ],
            selected: <Duration?>{selectedTarget},
            onSelectionChanged: (value) => onChanged(value.single),
          ),
          if (selectedTarget == _customTargetMarker) ...[
            const SizedBox(height: 12),
            TextField(
              controller: customMinutesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Örn. 90',
                suffixText: 'dk',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActiveTimerPanel extends ConsumerWidget {
  const _ActiveTimerPanel({required this.timer});

  final FocusTimerState timer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final remaining = timer.displayedRemaining;
    final progress = timer.targetProgress;
    final displayDuration = remaining ?? timer.displayedElapsed;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          remaining == null ? 'ODAK OTURUMU' : 'KALAN SÜRE',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          formatDuration(displayDuration, showSeconds: true),
          textAlign: TextAlign.center,
          style: theme.textTheme.displayLarge?.copyWith(
            fontSize: 88,
            fontWeight: FontWeight.w800,
            fontFeatures: const <FontFeature>[
              FontFeature.tabularFigures(),
            ],
          ),
        ),
        if (progress != null) ...[
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(value: progress, minHeight: 12),
          ),
          const SizedBox(height: 10),
          Text('${formatDuration(timer.displayedElapsed)} çalışıldı'),
        ],
        const SizedBox(height: 34),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: timer.isRunning
                      ? ref.read(focusTimerProvider.notifier).pause
                      : ref.read(focusTimerProvider.notifier).resume,
                  icon: Icon(timer.isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(timer.isRunning ? 'Duraklat' : 'Devam et'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _finish(context, ref),
                  icon: const Icon(Icons.stop_rounded),
                  label: const Text('Bitir'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => _confirmDiscard(context, ref),
          child: const Text('Oturumu iptal et'),
        ),
      ],
    );
  }

  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    final focusLevel = await showDialog<int>(
      context: context,
      builder: (context) => const _FocusDialog(),
    );
    if (focusLevel == null || !context.mounted) return;
    final session = await ref
        .read(focusTimerProvider.notifier)
        .finish(focusLevel: focusLevel);
    if (!context.mounted || session == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${formatDuration(session.duration)} çalışma kaydedildi.',
        ),
      ),
    );
  }

  Future<void> _confirmDiscard(BuildContext context, WidgetRef ref) async {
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
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 7),
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        child,
      ],
    );
  }
}

class _CategoryNameDialog extends StatefulWidget {
  const _CategoryNameDialog();

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Kategori ekle'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(hintText: 'Örn. Matematik'),
        onSubmitted: (_) => _save(),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Ekle'),
        ),
      ],
    );
  }

  void _save() => Navigator.pop(context, _controller.text);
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
