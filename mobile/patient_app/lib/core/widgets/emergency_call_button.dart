import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../constants/emergency_numbers.dart';
import '../services/phone_dialer.dart';
import '../theme/app_colors.dart';

/// Red "Call ambulance 123" button, shown on every emergency screen.
/// Opens the phone's dialer; if that fails, shows the number to dial by hand.
class EmergencyCallButton extends ConsumerWidget {
  const EmergencyCallButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.emergency,
        foregroundColor: Colors.white,
      ),
      icon: const Icon(Icons.call),
      label: Text(l10n.callAmbulance),
      onPressed: () => _callAmbulance(context, ref),
    );
  }

  Future<void> _callAmbulance(BuildContext context, WidgetRef ref) async {
    final opened = await ref
        .read(phoneDialerProvider)
        .openDialer(EmergencyNumbers.ambulance);

    // After an await, the screen may have closed: check before using context.
    if (opened || !context.mounted) return;

    final l10n = context.l10n;
    final theme = Theme.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.dialerUnavailableTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.dialerUnavailableBody, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Text(
              EmergencyNumbers.ambulance,
              style: theme.textTheme.displayMedium?.copyWith(
                color: AppColors.emergency,
                fontWeight: FontWeight.bold,
              ),
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}