import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/emergency_call_button.dart';
import '../../../l10n/l10n.dart';

/// Screen 9 – Emergency Confirmation.
/// Life-threatening → call 123 now. Otherwise → the NABD assistant.
class EmergencyConfirmationScreen extends ConsumerWidget {
  const EmergencyConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final dangerSigns = [
      l10n.dangerSignUnconscious,
      l10n.dangerSignBreathing,
      l10n.dangerSignChestPain,
      l10n.dangerSignBleeding,
      l10n.dangerSignStroke,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.confirmAppBarTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.emergency, size: 64, color: AppColors.emergency),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.confirmQuestion,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),

            // 1) Danger signs → 123. Placed FIRST on purpose.
            Card(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.dangerSignsTitle, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (final sign in dangerSigns)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.warning_amber, size: 20, color: AppColors.emergency),
                            const SizedBox(width: 8),
                            Expanded(child: Text(sign)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const EmergencyCallButton(),
            const SizedBox(height: 32),

            // 2) Not life-threatening → the assistant.
            Text(l10n.confirmOtherwise, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.chat),
              label: Text(l10n.talkToAssistant),
              onPressed: () => context.push(AppScreen.aiAssistant.path),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.assistantDisclaimer,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // 3) Leave.
            TextButton(
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go(AppScreen.home.path),
              child: Text(l10n.notNow),
            ),
          ],
        ),
      ),
    );
  }
}