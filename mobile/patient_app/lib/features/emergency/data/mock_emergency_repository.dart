import 'dart:async';

import '../domain/emergency_repository.dart';
import '../domain/emergency_request.dart';
import '../domain/emergency_status.dart';

/// How a mock request ends, so every branch of the UI can be tested.
enum MockOutcome { accepted, timedOut }

/// Fake [EmergencyRepository] for development and tests.
///
/// Simulates: searching → (stepDelay) → requestSent → (stepDelay) → [outcome].
/// Uses obviously fake data only. Never real patient or doctor information.
class MockEmergencyRepository implements EmergencyRepository {
  MockEmergencyRepository({
    this.stepDelay = const Duration(seconds: 3),
    this.outcome = MockOutcome.accepted,
  });

  final Duration stepDelay;
  final MockOutcome outcome;

  final Map<String, _MockRequest> _requests = {};
  int _counter = 0;

  @override
  Future<String> createRequest({required String caseId}) async {
    final id = 'mock-request-${++_counter}';
    final request = _MockRequest(
      EmergencyRequest(
        id: id,
        status: EmergencyStatus.searching,
        updatedAt: DateTime.now(),
      ),
    );
    _requests[id] = request;
    unawaited(_runScript(request));
    return id;
  }

  /// Plays the fake timeline. Stops early if the request was cancelled.
  Future<void> _runScript(_MockRequest request) async {
    await Future<void>.delayed(stepDelay);
    if (request.isFinished) return;
    request.update(EmergencyStatus.requestSent);

    await Future<void>.delayed(stepDelay);
    if (request.isFinished) return;
    switch (outcome) {
      case MockOutcome.accepted:
        request.update(EmergencyStatus.accepted, doctorName: 'د. تجريبي (Mock Doctor)');
      case MockOutcome.timedOut:
        request.update(EmergencyStatus.timedOut);
    }
  }

  @override
  Stream<EmergencyRequest> watchRequest(String requestId) {
    final request = _requests[requestId];
    if (request == null) {
      return Stream.error(
        ArgumentError.value(requestId, 'requestId', 'Unknown request'),
      );
    }
    return request.stream;
  }

  @override
  Future<void> cancelRequest(String requestId) async {
    final request = _requests[requestId];
    if (request == null || request.isFinished) return;
    request.update(EmergencyStatus.cancelled);
  }
}

/// One fake request: remembers its latest state and broadcasts changes.
class _MockRequest {
  _MockRequest(this.current);

  EmergencyRequest current;
  final StreamController<EmergencyRequest> _changes =
      StreamController<EmergencyRequest>.broadcast();

  bool get isFinished => current.status.isFinal;

  /// Every listener first gets the current state, then live changes.
  Stream<EmergencyRequest> get stream => Stream.multi((listener) {
        listener.add(current);
        if (isFinished) {
          listener.close();
          return;
        }
        final subscription = _changes.stream.listen(
          listener.add,
          onDone: listener.close,
        );
        listener.onCancel = subscription.cancel;
      });

  void update(EmergencyStatus status, {String? doctorName}) {
    current = current.copyWith(
      status: status,
      doctorName: doctorName,
      updatedAt: DateTime.now(),
    );
    _changes.add(current);
    if (status.isFinal) _changes.close();
  }
}