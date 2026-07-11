import 'dart:math' as math;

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
      child: Stack(
        children: <Widget>[
          const _ClockFocusBackdrop(),
          Center(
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
        ],
      ),
    );
  }

  Future<void> _start() async {
    final customTarget = _selectedTarget == _customTargetMarker
        ? _readCustomDuration()
        : _selectedTarget;
    await ref
        .read(focusTimerProvider.notifier)
        .start(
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
      final category = await ref
          .read(studyRepositoryProvider)
          .createCategory(name.trim());
      setState(() => _selectedCategoryId = category.id);
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kategori eklenemedi. Adı benzersiz olmalı.'),
        ),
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

class _ClockFocusBackdrop extends StatelessWidget {
  const _ClockFocusBackdrop();

  @override
  Widget build(BuildContext context) {
    return const Positioned.fill(
      child: IgnorePointer(child: CustomPaint(painter: _ClockFocusPainter())),
    );
  }
}

class _ClockFocusPainter extends CustomPainter {
  const _ClockFocusPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFFFFFBF5), Color(0xFFEAF7FF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);

    final cloudPaint = Paint()
      ..color = const Color(0xFFBDE0FE).withValues(alpha: 0.34);
    _drawCloud(
      canvas,
      Offset(size.width * 0.20, size.height * 0.20),
      52,
      cloudPaint,
    );
    _drawCloud(
      canvas,
      Offset(size.width * 0.72, size.height * 0.18),
      68,
      cloudPaint,
    );

    final arcPaint = Paint()
      ..color = const Color(0xFF0B4F71).withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i += 1) {
      final rect = Rect.fromCircle(
        center: Offset(size.width * (0.24 + i * 0.17), size.height * 0.70),
        radius: 72 + i * 12,
      );
      canvas.drawArc(rect, math.pi * 1.08, math.pi * 0.72, false, arcPaint);
    }

    _drawMiniClock(
      canvas,
      Offset(size.width * 0.16, size.height * 0.75),
      54,
      const Color(0xFFBDE0FE),
      0.30,
    );
    _drawMiniClock(
      canvas,
      Offset(size.width * 0.36, size.height * 0.72),
      68,
      const Color(0xFFEDE3FF),
      0.55,
    );
    _drawMiniClock(
      canvas,
      Offset(size.width * 0.78, size.height * 0.74),
      58,
      const Color(0xFFFFD166),
      0.72,
    );

    final sparkle = Paint()
      ..color = const Color(0xFF7C3AED).withValues(alpha: 0.28);
    for (final offset in <Offset>[
      Offset(size.width * 0.12, size.height * 0.28),
      Offset(size.width * 0.84, size.height * 0.34),
      Offset(size.width * 0.62, size.height * 0.12),
    ]) {
      canvas.drawCircle(offset, 5, sparkle);
      canvas.drawCircle(offset.translate(12, -10), 3, sparkle);
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double radius, Paint paint) {
    canvas.drawCircle(
      center.translate(-radius * 0.46, 0),
      radius * 0.45,
      paint,
    );
    canvas.drawCircle(
      center.translate(-radius * 0.10, -radius * 0.14),
      radius * 0.58,
      paint,
    );
    canvas.drawCircle(center.translate(radius * 0.34, 0), radius * 0.40, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, radius * 0.18),
          width: radius * 1.55,
          height: radius * 0.46,
        ),
        Radius.circular(radius),
      ),
      paint,
    );
  }

  void _drawMiniClock(
    Canvas canvas,
    Offset center,
    double radius,
    Color faceColor,
    double handTurn,
  ) {
    final outline = Paint()
      ..color = const Color(0xFF0B4F71).withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.10;
    final face = Paint()..color = faceColor.withValues(alpha: 0.58);
    canvas.drawCircle(center, radius, face);
    canvas.drawCircle(center, radius, outline);

    final tickPaint = Paint()
      ..color = const Color(0xFF0B4F71).withValues(alpha: 0.72)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i += 1) {
      final angle = -math.pi / 2 + i * math.pi / 6;
      final start =
          center + Offset(math.cos(angle), math.sin(angle)) * radius * 0.72;
      final end =
          center + Offset(math.cos(angle), math.sin(angle)) * radius * 0.84;
      canvas.drawLine(start, end, tickPaint);
    }

    final handPaint = Paint()
      ..color = const Color(0xFF0B4F71)
      ..strokeWidth = radius * 0.08
      ..strokeCap = StrokeCap.round;
    final minuteAngle = -math.pi / 2 + handTurn * math.pi * 2;
    final hourAngle = -math.pi / 2 + (handTurn + 0.18) * math.pi * 2;
    canvas.drawLine(
      center,
      center +
          Offset(math.cos(minuteAngle), math.sin(minuteAngle)) * radius * 0.62,
      handPaint,
    );
    canvas.drawLine(
      center,
      center + Offset(math.cos(hourAngle), math.sin(hourAngle)) * radius * 0.42,
      handPaint,
    );
    canvas.drawCircle(
      center,
      radius * 0.10,
      Paint()..color = const Color(0xFF7C3AED),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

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
              ButtonSegment<Duration?>(value: null, label: Text('Kronometre')),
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
    final decorativeProgress =
        progress ?? ((timer.displayedElapsed.inSeconds % 3600) / 3600);
    final subtitle = remaining == null
        ? '${formatDuration(timer.displayedElapsed)} çalışıldı'
        : '${formatDuration(timer.displayedElapsed)} çalışıldı';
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
        const SizedBox(height: 20),
        _StopwatchDial(
          progress: decorativeProgress,
          value: formatDuration(displayDuration, showSeconds: true),
          subtitle: subtitle,
        ),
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

class _StopwatchDial extends StatelessWidget {
  const _StopwatchDial({
    required this.progress,
    required this.value,
    required this.subtitle,
  });

  final double progress;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 360,
      height: 360,
      child: CustomPaint(
        painter: _StopwatchDialPainter(progress: progress),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                value,
                textAlign: TextAlign.center,
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: 58,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0B4F71),
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(subtitle, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _StopwatchDialPainter extends CustomPainter {
  const _StopwatchDialPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 18;
    final bodyPaint = Paint()..color = const Color(0xFFEAF7FF);
    final ringPaint = Paint()
      ..color = const Color(0xFF0B4F71)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16;
    final softRingPaint = Paint()
      ..color = const Color(0xFFBDE0FE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 34;

    final buttonRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(center.dx, 28), width: 76, height: 42),
      const Radius.circular(16),
    );
    canvas.drawRRect(buttonRect, Paint()..color = const Color(0xFF0B4F71));
    canvas.drawCircle(center, radius, bodyPaint);
    canvas.drawCircle(center, radius, softRingPaint);
    canvas.drawCircle(center, radius, ringPaint);

    final wedgePaint = Paint()
      ..color = const Color(0xFFFF8A5B).withValues(alpha: 0.78)
      ..style = PaintingStyle.fill;
    final sweep = progress.clamp(0.0, 1.0) * math.pi * 2;
    final wedge = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: radius - 28),
        -math.pi / 2,
        sweep,
        false,
      )
      ..close();
    canvas.drawPath(wedge, wedgePaint);
    canvas.drawCircle(
      center,
      radius - 58,
      Paint()..color = const Color(0xFFFFFBF5),
    );

    final tickPaint = Paint()
      ..color = const Color(0xFF0B4F71)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i += 1) {
      final angle = -math.pi / 2 + i * math.pi / 30;
      final isMajor = i % 5 == 0;
      final start =
          center +
          Offset(math.cos(angle), math.sin(angle)) *
              (radius - (isMajor ? 40 : 30));
      final end =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 18);
      tickPaint.strokeWidth = isMajor ? 4 : 2;
      tickPaint.color = const Color(
        0xFF0B4F71,
      ).withValues(alpha: isMajor ? 0.70 : 0.36);
      canvas.drawLine(start, end, tickPaint);
    }

    final bellPaint = Paint()..color = const Color(0xFFFFAFCC);
    canvas.drawArc(
      Rect.fromCircle(center: center.translate(-102, -132), radius: 40),
      math.pi,
      math.pi,
      false,
      bellPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center.translate(102, -132), radius: 40),
      math.pi,
      math.pi,
      false,
      bellPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _StopwatchDialPainter oldDelegate) {
    return oldDelegate.progress != progress;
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
        FilledButton(onPressed: _save, child: const Text('Ekle')),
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
