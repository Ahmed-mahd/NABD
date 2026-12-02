import 'emergency_request.dart';

/// What the patient app needs from the emergency coordination service.
///
/// Screens depend ONLY on this interface. Today it is implemented by
/// MockEmergencyRepository; later by a real implementation that talks to
/// the backend / Ahmed's coordination agent. No screen changes when that happens.
abstract interface class EmergencyRepository {
  /// Starts a doctor search for the AI-prepared case [caseId].
  /// Returns the new request's id.
  Future<String> createRequest({required String caseId});

  /// Live updates for one request. Emits the current state first, then every
  /// change. Completes after a final status (see [EmergencyStatus.isFinal]).
  Stream<EmergencyRequest> watchRequest(String requestId);

  /// Cancels a request that is still in progress. Does nothing if it is
  /// already final.
  Future<void> cancelRequest(String requestId);
}