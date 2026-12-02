import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

/// "This is a prototype, not a medical device" notice, shown on every
/// keychain screen. Required honesty for a student-built sensor.
class PrototypeNote extends StatelessWidget {
  const PrototypeNote({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.keychainPrototypeNote,
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
