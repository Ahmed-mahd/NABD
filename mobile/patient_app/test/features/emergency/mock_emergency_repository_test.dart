import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabd_patient/features/emergency/data/emergency_repository_provider.dart';
import 'package:nabd_patient/features/emergency/data/mock_emergency_repository.dart';
import 'package:nabd_patient/features/emergency/domain/emergency_status.dart';

void main() {
  group('MockEmergencyRepository', () {
    test('happy path: searching → requestSent → accepted', () async {
      final repo = MockEmergencyRepository(stepDelay: Duration.zero);
      final id = await repo.createRequest(caseId: 'case-1');

      final updates = await repo.watchRequest(id).toList();

      expect(updates.map((r) => r.status), [
        EmergencyStatus.searching,
        EmergencyStatus.requestSent,
        EmergencyStatus.accepted,
      ]);
      expect(updates.last.doctorName, isNotNull);
    });

    test('unhappy path: no doctor accepts → timedOut', () async {
      final repo = MockEmergencyRepository(
        stepDelay: Duration.zero,
        outcome: MockOutcome.timedOut,
      );
      final id = await repo.createRequest(caseId: 'case-2');

      final statuses = await repo.watchRequest(id).map((r) => r.status).toList();

      expect(statuses.last, EmergencyStatus.timedOut);
      expect(statuses, isNot(contains(EmergencyStatus.accepted)));
    });

    test('cancelling stops the search', () async {
      final repo = MockEmergencyRepository(
        stepDelay: const Duration(milliseconds: 50),
      );
      final id = await repo.createRequest(caseId: 'case-3');

      final statusesFuture = repo.watchRequest(id).map((r) => r.status).toList();
      await repo.cancelRequest(id);

      expect(await statusesFuture, [
        EmergencyStatus.searching,
        EmergencyStatus.cancelled,
      ]);
    });

    test('a late listener still gets the current state', () async {
      final repo = MockEmergencyRepository(stepDelay: Duration.zero);
      final id = await repo.createRequest(caseId: 'case-4');
      await repo.watchRequest(id).toList(); // let it finish

      final late = await repo.watchRequest(id).toList();

      expect(late.single.status, EmergencyStatus.accepted);
    });

    test('unknown request id reports an error', () {
      final repo = MockEmergencyRepository();

      expect(repo.watchRequest('does-not-exist'), emitsError(isA<ArgumentError>()));
    });
  });

  test('the app uses the mock repository until the real service is ready', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(emergencyRepositoryProvider), isA<MockEmergencyRepository>());
  });
}