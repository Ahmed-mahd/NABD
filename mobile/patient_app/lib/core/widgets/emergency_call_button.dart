import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';

/// Red "Call ambulance 123" button, shown on every emergency screen.
class EmergencyCallButton extends StatelessWidget {
  const EmergencyCallButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.emergency,
        foregroundColor: Colors.white,
      ),
      icon: const Icon(Icons.call),
      label: Text(l10n.callAmbulance),
      onPressed: () {
        // TODO(ali): Step 5d makes this dial 123 directly (url_launcher).
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.callAmbulanceNotReady)),
        );
      },
    );
  }
}