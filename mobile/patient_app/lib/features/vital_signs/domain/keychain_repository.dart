import 'keychain_device.dart';
import 'vital_signs.dart';

/// What the patient app needs from the NABD keychain.
///
/// Screens depend ONLY on this interface. Today it is implemented by
/// MockKeychainRepository (a simulated device); later by a real
/// Bluetooth Low Energy implementation following
/// shared/api_contracts/keychain_ble.md. No screen changes when that happens.
abstract interface class KeychainRepository {
  /// Looks for nearby keychains. Emits the growing list of devices found,
  /// and a final update with `isScanning: false` when the scan ends.
  Stream<KeychainScan> scan();

  /// Connects to the device with [deviceId].
  /// Throws [KeychainException] if it can't connect.
  Future<void> connect(String deviceId);

  /// Disconnects from the current device, if any.
  Future<void> disconnect();

  /// The connected device (null when none). Emits the current value first,
  /// then every change.
  Stream<KeychainDevice?> watchConnectedDevice();

  /// Live readings while connected. Emits the latest reading first (if any),
  /// then every new one.
  Stream<VitalSigns> watchVitals();

  /// Releases timers and connections. Call when the repository is no longer used.
  void dispose();
}
