import 'package:flutter/material.dart';
import 'package:study_os/core/time/duration_formatter.dart';
import 'package:study_os/features/sessions/domain/study_session.dart';

class SessionTile extends StatelessWidget {
  const SessionTile({required this.session, super.key});

  final StudySession session;

  @override
  Widget build(BuildContext context) {
    final category = session.category;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
          ],
        ),
      ),
    );
  }
}
