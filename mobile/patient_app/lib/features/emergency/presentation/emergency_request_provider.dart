import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/emergency_repository_provider.dart';
import '../domain/emergency_request.dart';

/// Watches an EXISTING emergency request by its id (unlike
/// doctorSearchProvider, which creates a new one).
///
/// Retry disabled so an unknown id shows an error at once instead of
/// being retried in the background.
final emergencyRequestProvider =
    StreamProvider.autoDispose.family<EmergencyRequest, String>(
  (ref, requestId) =>
      ref.watch(emergencyRepositoryProvider).watchRequest(requestId),
  retry: (_, _) => null,
);