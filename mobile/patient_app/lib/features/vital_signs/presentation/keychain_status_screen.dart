import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../l10n/l10n.dart';
import '../data/keychain_repository_provider.dart';
import '../domain/keychain_device.dart';
import '../domain/vital_signs.dart';
import 'keychain_providers.dart';
import 'prototype_note.dart';

/// Screen 19 – Keychain Status & Live Vitals.
///
/// Shows readings exactly as measured. It never labels them "normal" or
/// "abnormal": judging vital signs is the doctor's job, and the device is
/// a prototype.
class KeychainStatusScreen extends ConsumerWidget {
  const KeychainStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final connection = ref.watch(keychainConnectionProvider);
    final device = connection.value;

    final List<Widget> content;
    if (device != null) {
      content = [
        _DeviceCard(device: device),
        const SizedBox(height: 16),
        const _VitalsSection(),
      ];
    } else if (connection.isLoading) {
      content = [const Center(child: CircularProgressIndicator())];
    } else {
      content = [const _NotConnectedView()];
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.keychainStatusTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...content,
            const SizedBox(height: 24),
            const PrototypeNote(),
          ],
        ),
      ),
    );
  }
}

class _DeviceCard extends ConsumerWidget {
  const _DeviceCard({required this.device});

  final KeychainDevice device;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        leading: Icon(Icons.bluetooth_connected, color: theme.colorScheme.secondary),
        title: Text(device.name),
        subtitle: Text(l10n.keychainConnected),
        trailing: TextButton(
          onPressed: () => ref.read(keychainRepositoryProvider).disconnect(),
          child: Text(l10n.keychainDisconnect),
        ),
      ),
    );
  }
}

class _NotConnectedView extends StatelessWidget {
  const _NotConnectedView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(Icons.bluetooth_disabled, size: 64, color: theme.colorScheme.outline),
        const SizedBox(height: 16),
        Text(
          l10n.keychainNotConnected,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.bluetooth_searching),
          label: Text(l10n.keychainConnectAction),
          onPressed: () => context.go(AppScreen.keychainPairing.path),
        ),
      ],
    );
  }
}

class _VitalsSection extends ConsumerWidget {
  const _VitalsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return switch (ref.watch(keychainVitalsProvider)) {
      AsyncData(:final value) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _VitalTile(
              icon: Icons.favorite,
              label: l10n.vitalHeartRate,
              measurement: value.heartRateBpm,
              format: (v) => '${v.round()} ${l10n.unitBpm}',
            ),
            _VitalTile(
              icon: Icons.air,
              label: l10n.vitalOxygen,
              measurement: value.spo2Percent,
              format: (v) => '${v.round()}%',
            ),
            _VitalTile(
              icon: Icons.thermostat,
              label: l10n.vitalTemperature,
              measurement: value.temperatureCelsius,
              format: (v) => '${v.toStringAsFixed(1)} °C',
            ),
            const SizedBox(height: 8),
            Text(
              l10n.vitalsUpdatedAt(
                MaterialLocalizations.of(context)
                    .formatTimeOfDay(TimeOfDay.fromDateTime(value.measuredAt)),
              ),
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      AsyncError() => Text(l10n.somethingWentWrong, textAlign: TextAlign.center),
      _ => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Flexible(child: Text(l10n.vitalWaiting)),
          ],
        ),
    };
  }
}

class _VitalTile extends StatelessWidget {
  const _VitalTile({
    required this.icon,
    required this.label,
    required this.measurement,
    required this.format,
  });

  final IconData icon;
  final String label;
  final Measurement measurement;
  final String Function(double value) format;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final valueText = switch (measurement.status) {
      // A valid measurement always carries a value (see Measurement.valid).
      MeasurementStatus.valid => format(measurement.value!),
      MeasurementStatus.noContact => l10n.vitalNoContact,
      MeasurementStatus.unavailable => l10n.vitalUnavailable,
    };

    return Card(
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(label),
        // Not a screen-reader live region on purpose: readings change every
        // few seconds and would be announced non-stop.
        subtitle: Text(valueText, style: theme.textTheme.headlineSmall),
      ),
    );
  }
}
