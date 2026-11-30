import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/emergency_repository_provider.dart';
import '../domain/emergency_request.dart';

/// Starts ONE doctor search for the case [caseId] and streams its updates.
///
/// - autoDispose: released when the screen closes, so the stream stops.
/// - retry disabled: Riverpod retries failed providers automatically by
///   default. Here a retry would silently create a SECOND emergency request,
///   so failures are shown to the patient instead.
final doctorSearchProvider =
    StreamProvider.autoDispose.family<EmergencyRequest, String>(
  (ref, caseId) async* {
    final repository = ref.watch(emergencyRepositoryProvider);
    final requestId = await repository.createRequest(caseId: caseId);
    yield* repository.watchRequest(requestId);
  },
  retry: (_, _) => null,
);