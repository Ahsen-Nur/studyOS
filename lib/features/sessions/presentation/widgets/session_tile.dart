import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/application/session_providers.dart';
import 'package:study_os/features/sessions/domain/study_category.dart';
import 'package:study_os/features/sessions/domain/study_repository.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

class SessionTile extends ConsumerWidget {
  const SessionTile({required this.session, super.key});

  final StudySession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = session.category;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
        child: Row(
          children: <Widget>[
            Container(
              width: 5,
              height: 48,
              decoration: BoxDecoration(
                color: category?.color ?? theme.colorScheme.outline,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    category?.name ?? 'Kategorisiz',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${formatClock(session.startedAt)} – '
                    '${formatClock(session.endedAt)}'
                    '${session.title.isEmpty ? '' : '  •  ${session.title}'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formatDuration(session.duration),
              style: theme.textTheme.labelLarge,
            ),
            PopupMenuButton<_SessionAction>(
              tooltip: 'Oturum işlemleri',
              onSelected: (action) async {
                switch (action) {
                  case _SessionAction.edit:
                    await _editSession(context, ref, session);
                  case _SessionAction.delete:
                    await _deleteSession(context, ref, session);
                }
              },
              itemBuilder: (context) => const <PopupMenuEntry<_SessionAction>>[
                PopupMenuItem<_SessionAction>(
                  value: _SessionAction.edit,
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Düzenle'),
                  ),
                ),
                PopupMenuItem<_SessionAction>(
                  value: _SessionAction.delete,
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Sil'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _SessionAction { edit, delete }

Future<void> _deleteSession(
  BuildContext context,
  WidgetRef ref,
  StudySession session,
) async {
  final approved = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Oturum silinsin mi?'),
      content: const Text('Bu kayıt kalıcı olarak silinecek.'),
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
  if (approved != true || !context.mounted) return;
  await ref.read(studyRepositoryProvider).deleteSession(session.id);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Oturum silindi.')),
  );
}

Future<void> _editSession(
  BuildContext context,
  WidgetRef ref,
  StudySession session,
) async {
  final categories = ref.read(categoriesProvider).value ?? <StudyCategory>[];
  final updated = await showDialog<StudySession>(
    context: context,
    builder: (context) => _SessionEditorDialog(
      session: session,
      categories: categories,
    ),
  );
  if (updated == null || !context.mounted) return;
  await ref.read(studyRepositoryProvider).updateSession(updated);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Oturum güncellendi.')),
  );
}

class _SessionEditorDialog extends StatefulWidget {
  const _SessionEditorDialog({
    required this.session,
    required this.categories,
  });

  final StudySession session;
  final List<StudyCategory> categories;

  @override
  State<_SessionEditorDialog> createState() => _SessionEditorDialogState();
}

class _SessionEditorDialogState extends State<_SessionEditorDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _durationController;
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.session.title);
    _durationController = TextEditingController(
      text: widget.session.duration.inMinutes.clamp(1, 9999).toString(),
    );
    _categoryId = widget.session.category?.id;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Oturumu düzenle'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Kategori',
              ),
              items: <DropdownMenuItem<String?>>[
                const DropdownMenuItem<String?>(
                  child: Text('Kategorisiz'),
                ),
                ...widget.categories.map(
                  (category) => DropdownMenuItem<String?>(
                    value: category.id,
                    child: Text(category.name),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Hedef / başlık'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Süre',
                suffixText: 'dk',
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Kaydet'),
        ),
      ],
    );
  }

  void _save() {
    final minutes = int.tryParse(_durationController.text.trim());
    if (minutes == null || minutes <= 0) return;
    StudyCategory? category;
    for (final candidate in widget.categories) {
      if (candidate.id == _categoryId) category = candidate;
    }
    final duration = Duration(minutes: minutes);
    Navigator.pop(
      context,
      widget.session.copyWith(
        category: category,
        clearCategory: category == null,
        title: _titleController.text,
        duration: duration,
        endedAt: widget.session.startedAt.add(duration),
      ),
    );
  }
}
