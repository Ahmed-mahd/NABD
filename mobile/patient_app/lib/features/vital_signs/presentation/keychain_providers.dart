import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/keychain_repository_provider.dart';
import '../domain/keychain_device.dart';
import '../domain/vital_signs.dart';

// Retry is disabled on all three: a failure is shown to the patient, who can
// try again deliberately, instead of being repeated silently in the background.

/// One scan for nearby keychains. Invalidate it to scan again.
final keychainScanProvider = StreamProvider.autoDispose<KeychainScan>(
  (ref) => ref.watch(keychainRepositoryProvider).scan(),
  retry: (_, _) => null,
);

/// The connected keychain, or null.
final keychainConnectionProvider = StreamProvider.autoDispose<KeychainDevice?>(
  (ref) => ref.watch(keychainRepositoryProvider).watchConnectedDevice(),
  retry: (_, _) => null,
);

/// Live readings from the connected keychain.
final keychainVitalsProvider = StreamProvider.autoDispose<VitalSigns>(
  (ref) => ref.watch(keychainRepositoryProvider).watchVitals(),
  retry: (_, _) => null,
);
