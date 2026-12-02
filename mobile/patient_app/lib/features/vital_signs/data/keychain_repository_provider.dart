import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/keychain_repository.dart';
import 'mock_keychain_repository.dart';

/// Which [KeychainRepository] the app uses.
///
/// THE ONE LINE TO CHANGE when the real Bluetooth implementation is ready:
/// replace `MockKeychainRepository()` with it.
final keychainRepositoryProvider = Provider<KeychainRepository>((ref) {
  final repository = MockKeychainRepository();
  ref.onDispose(repository.dispose);
  return repository;
});
