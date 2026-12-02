import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../l10n/l10n.dart';
import '../data/keychain_repository_provider.dart';
import '../domain/keychain_device.dart';
import 'keychain_providers.dart';
import 'prototype_note.dart';

/// Screen 18 – Keychain Pairing: find a nearby NABD keychain and connect.
class KeychainPairingScreen extends ConsumerStatefulWidget {
  const KeychainPairingScreen({super.key});

  @override
  ConsumerState<KeychainPairingScreen> createState() => _KeychainPairingScreenState();
}

class _KeychainPairingScreenState extends ConsumerState<KeychainPairingScreen> {
  /// The device currently being connected to, if any. Only one at a time.
  String? _connectingId;

  Future<void> _connect(KeychainDevice device) async {
    setState(() => _connectingId = device.id);
    try {
      await ref.read(keychainRepositoryProvider).connect(device.id);
      if (!mounted) return;
      context.go(AppScreen.keychainStatus.path);
    } on Exception {
      if (!mounted) return;
      setState(() => _connectingId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.keychainConnectFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scan = ref.watch(keychainScanProvider);

    final List<Widget> results = switch (scan) {
      AsyncData(:final value) => _buildResults(context, value),
      AsyncError() => [
          Text(l10n.somethingWentWrong, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          _searchAgainButton(context),
        ],
      _ => [const Center(child: CircularProgressIndicator())],
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.keychainPairingTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Icon(Icons.bluetooth_searching, size: 64, color: theme.colorScheme.secondary),
            const SizedBox(height: 16),
            Text(
              l10n.keychainPairingIntro,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ...results,
            const SizedBox(height: 24),
            const PrototypeNote(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildResults(BuildContext context, KeychainScan scan) {
    final l10n = context.l10n;
    return [
      for (final device in scan.devices)
        Card(
          child: ListTile(
            leading: const Icon(Icons.bluetooth),
            title: Text(device.name),
            trailing: _connectingId == device.id
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                : TextButton(
                    // Disabled while another device is connecting.
                    onPressed: _connectingId == null ? () => _connect(device) : null,
                    child: Text(l10n.keychainConnect),
                  ),
          ),
        ),
      if (scan.isScanning)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Flexible(child: Text(l10n.keychainSearching)),
            ],
          ),
        ),
      if (!scan.isScanning && scan.devices.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(l10n.keychainNoneFound, textAlign: TextAlign.center),
        ),
      if (!scan.isScanning) _searchAgainButton(context),
    ];
  }

  Widget _searchAgainButton(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.refresh),
      label: Text(context.l10n.keychainSearchAgain),
      onPressed: () => ref.invalidate(keychainScanProvider),
    );
  }
}
