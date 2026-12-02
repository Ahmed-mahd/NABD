import 'package:flutter_test/flutter_test.dart';
import 'package:nabd_patient/features/vital_signs/data/mock_keychain_repository.dart';
import 'package:nabd_patient/features/vital_signs/domain/keychain_device.dart';
import 'package:nabd_patient/features/vital_signs/domain/vital_signs.dart';

void main() {
  group('MockKeychainRepository', () {
    late MockKeychainRepository repo;
    tearDown(() => repo.dispose());

    test('scan finds the simulated keychains, then stops', () async {
      repo = MockKeychainRepository(stepDelay: Duration.zero);

      final updates = await repo.scan().toList();

      expect(updates.first.isScanning, isTrue);
      expect(updates.last.isScanning, isFalse);
      expect(updates.last.devices.map((d) => d.name), ['NABD-A1B2', 'NABD-C3D4']);
    });

    test('scan with nothing nearby ends with an empty list', () async {
      repo = MockKeychainRepository(stepDelay: Duration.zero, findsDevices: false);

      final updates = await repo.scan().toList();

      expect(updates.last.isScanning, isFalse);
      expect(updates.last.devices, isEmpty);
    });

    test('connecting reports the device and plausible readings', () async {
      repo = MockKeychainRepository(
        stepDelay: Duration.zero,
        readingInterval: const Duration(hours: 1),
      );

      await repo.connect('mock-a1b2');

      final device = await repo.watchConnectedDevice().first;
      expect(device?.name, 'NABD-A1B2');

      final reading = await repo.watchVitals().first;
      expect(reading.heartRateBpm.status, MeasurementStatus.valid);
      expect(reading.heartRateBpm.value, inInclusiveRange(72, 86));
      expect(reading.spo2Percent.value, inInclusiveRange(96, 99));
      expect(reading.temperatureCelsius.value, inInclusiveRange(36.5, 37.21));
    });

    test('no skin contact is an explicit status, never a number', () async {
      repo = MockKeychainRepository(
        stepDelay: Duration.zero,
        readingInterval: const Duration(hours: 1),
        noContact: true,
      );

      await repo.connect('mock-a1b2');
      final reading = await repo.watchVitals().first;

      expect(reading.heartRateBpm.status, MeasurementStatus.noContact);
      expect(reading.heartRateBpm.value, isNull);
      expect(reading.spo2Percent.status, MeasurementStatus.noContact);
      expect(reading.spo2Percent.value, isNull);
    });

    test('connecting to an unknown device throws', () async {
      repo = MockKeychainRepository(stepDelay: Duration.zero);

      await expectLater(repo.connect('nope'), throwsA(isA<KeychainException>()));
      expect(await repo.watchConnectedDevice().first, isNull);
    });

    test('a failed connection throws and stays disconnected', () async {
      repo = MockKeychainRepository(stepDelay: Duration.zero, failConnection: true);

      await expectLater(repo.connect('mock-a1b2'), throwsA(isA<KeychainException>()));
      expect(await repo.watchConnectedDevice().first, isNull);
    });

    test('connect then disconnect is reported to listeners', () async {
      repo = MockKeychainRepository(
        stepDelay: Duration.zero,
        readingInterval: const Duration(hours: 1),
      );
      final events = <KeychainDevice?>[];
      final subscription = repo.watchConnectedDevice().listen(events.add);

      await repo.connect('mock-a1b2');
      await repo.disconnect();
      await Future<void>.delayed(Duration.zero);

      expect(events.map((d) => d?.name), [null, 'NABD-A1B2', null]);
      await subscription.cancel();
    });
  });
}
