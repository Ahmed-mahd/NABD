import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';

/// Screen 8 – Home. The root of the signed-in app.
///
/// Layout rule: the emergency entry comes FIRST, before any other feature,
/// so a patient in trouble never has to search for it.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    // Dart 3 records: a small, typed bundle of values without a class.
    final services = [
      (icon: Icons.medical_services, label: l10n.navDoctors, screen: AppScreen.doctors),
      (icon: Icons.event, label: l10n.navAppointments, screen: AppScreen.appointments),
      (icon: Icons.folder_shared, label: l10n.navMedicalRecords, screen: AppScreen.medicalRecords),
      (icon: Icons.medication, label: l10n.navPrescriptions, screen: AppScreen.prescriptions),
      (icon: Icons.local_hospital, label: l10n.navNearby, screen: AppScreen.nearbyServices),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: l10n.navNotifications,
            onPressed: () => context.push(AppScreen.notifications.path),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: l10n.navProfile,
            onPressed: () => context.push(AppScreen.profileSettings.path),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Semantics(
              header: true,
              child: Text(l10n.homeGreeting, style: theme.textTheme.headlineSmall),
            ),
            const SizedBox(height: 4),
            Text(l10n.homeSubtitle, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),

            // 1) Emergency first.
            _EmergencyCard(
              onTap: () => context.push(AppScreen.emergencyConfirmation.path),
            ),
            const SizedBox(height: 16),

            // 2) The NABD keychain (vital signs device).
            Card(
              child: ListTile(
                leading: Icon(Icons.favorite, color: theme.colorScheme.secondary),
                title: Text(l10n.homeKeychainTitle),
                subtitle: Text(l10n.homeKeychainSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppScreen.keychainPairing.path),
              ),
            ),
            const SizedBox(height: 24),

            // 3) Everything else.
            Text(l10n.homeServicesTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final service in services)
              Card(
                child: ListTile(
                  leading: Icon(service.icon, color: theme.colorScheme.primary),
                  title: Text(service.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(service.screen.path),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The large red "I need medical help now" card. Red is reserved for
/// emergencies (see AppColors.emergency), so nothing else on Home is red.
class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(16);

    return Semantics(
      button: true,
      child: Material(
        color: AppColors.emergency,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(Icons.emergency, size: 48, color: Colors.white),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeEmergencyTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.homeEmergencySubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
