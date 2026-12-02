import 'dart:async';
import 'dart:math';

import '../domain/keychain_device.dart';
import '../domain/keychain_repository.dart';
import '../domain/vital_signs.dart';

/// Simulated NABD keychain for development and tests, until the real
/// device and its Bluetooth code exist.
///
/// Uses obviously fake devices and plausible random readings only.
class MockKeychainRepository implements KeychainRepository {
  MockKeychainRepository({
    this.stepDelay = const Duration(seconds: 1),
    this.readingInterval = const Duration(seconds: 2),
    this.findsDevices = true,
    this.failConnection = false,
    this.noContact = false,
    Random? random,
  }) : _random = random ?? Random();

  /// Time between scan updates, and how long connecting takes.
  final Duration stepDelay;

  /// Time between readings while connected.
  final Duration readingInterval;

  /// false simulates "no keychain nearby".
  final bool findsDevices;

  /// true simulates a failed connection.
  final bool failConnection;

  /// true simulates the sensor not touching the skin.
  final bool noContact;

  final Random _random;

  static const List<KeychainDevice> simulatedDevices = [
    KeychainDevice(id: 'mock-a1b2', name: 'NABD-A1B2'),
    KeychainDevice(id: 'mock-c3d4', name: 'NABD-C3D4'),
  ];

  KeychainDevice? _connected;
  VitalSigns? _latest;
  Timer? _readingTimer;

  final StreamController<KeychainDevice?> _connectionChanges =
      StreamController<KeychainDevice?>.broadcast();
  final StreamController<VitalSigns> _vitalsChanges =
      StreamController<VitalSigns>.broadcast();

  @override
  Stream<KeychainScan> scan() async* {
    yield const KeychainScan(devices: [], isScanning: true);
    if (findsDevices) {
      await Future<void>.delayed(stepDelay);
      yield KeychainScan(devices: simulatedDevices.sublist(0, 1), isScanning: true);
      await Future<void>.delayed(stepDelay);
      yield const KeychainScan(devices: simulatedDevices, isScanning: true);
    }
    await Future<void>.delayed(stepDelay);
    yield KeychainScan(
      devices: findsDevices ? simulatedDevices : const [],
      isScanning: false,
    );
  }

  @override
  Future<void> connect(String deviceId) async {
    await Future<void>.delayed(stepDelay);
    if (failConnection) {
      throw const KeychainException('Connection failed (simulated)');
    }
    final matches = simulatedDevices.where((d) => d.id == deviceId);
    if (matches.isEmpty) {
      throw KeychainException('Unknown device: $deviceId');
    }

    _connected = matches.first;
    _connectionChanges.add(_connected);

    _emitReading();
    _readingTimer?.cancel();
    _readingTimer = Timer.periodic(readingInterval, (_) => _emitReading());
  }

  @override
  Future<void> disconnect() async {
    _readingTimer?.cancel();
    _readingTimer = null;
    _latest = null;
    if (_connected != null) {
      _connected = null;
      _connectionChanges.add(null);
    }
  }

  @override
  Stream<KeychainDevice?> watchConnectedDevice() => Stream.multi((listener) {
        listener.add(_connected);
        final subscription = _connectionChanges.stream.listen(
          listener.add,
          onDone: listener.close,
        );
        listener.onCancel = subscription.cancel;
      });

  @override
  Stream<VitalSigns> watchVitals() => Stream.multi((listener) {
        final latest = _latest;
        if (latest != null) listener.add(latest);
        final subscription = _vitalsChanges.stream.listen(
          listener.add,
          onDone: listener.close,
        );
        listener.onCancel = subscription.cancel;
      });

  @override
  void dispose() {
    _readingTimer?.cancel();
    _connectionChanges.close();
    _vitalsChanges.close();
  }

  /// Plausible resting values: HR 72–86 bpm, SpO2 96–99 %, 36.5–37.2 °C.
  void _emitReading() {
    final reading = VitalSigns(
      heartRateBpm: noContact
          ? const Measurement.noContact()
          : Measurement.valid((72 + _random.nextInt(15)).toDouble()),
      spo2Percent: noContact
          ? const Measurement.noContact()
          : Measurement.valid((96 + _random.nextInt(4)).toDouble()),
      temperatureCelsius: Measurement.valid(36.5 + _random.nextInt(8) / 10),
      measuredAt: DateTime.now(),
    );
    _latest = reading;
    _vitalsChanges.add(reading);
  }
}
