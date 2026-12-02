/// A NABD keychain found nearby or connected over Bluetooth Low Energy.
class KeychainDevice {
  const KeychainDevice({required this.id, required this.name});

  /// Platform Bluetooth identifier (MAC address on Android).
  final String id;

  /// Advertised name, always starting with "NABD-" (see the BLE contract).
  final String name;
}

/// One update while scanning: the devices found so far, and whether the
/// scan is still running.
class KeychainScan {
  const KeychainScan({required this.devices, required this.isScanning});

  final List<KeychainDevice> devices;
  final bool isScanning;
}

/// Something went wrong talking to the keychain (scan, connect, read).
class KeychainException implements Exception {
  const KeychainException(this.message);

  final String message;

  @override
  String toString() => 'KeychainException: $message';
}
