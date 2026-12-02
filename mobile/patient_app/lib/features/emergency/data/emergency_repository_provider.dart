import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/emergency_repository.dart';
import 'mock_emergency_repository.dart';

/// Which [EmergencyRepository] the app uses.
///
/// THE ONE LINE TO CHANGE when the real coordination service is ready:
/// replace `MockEmergencyRepository()` with the real implementation.
/// Screens never construct a repository themselves; they ask this provider.
final emergencyRepositoryProvider = Provider<EmergencyRepository>(
  (ref) => MockEmergencyRepository(),
);