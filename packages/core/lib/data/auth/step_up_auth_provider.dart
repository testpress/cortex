import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_provider.dart';
import 'auth_repository.dart';

/// Tracks whether the signed-in user has recently confirmed their password
/// for protected actions (such as opening the Discussion Forum).
class StepUpAuthNotifier extends StateNotifier<DateTime?> {
  StepUpAuthNotifier(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(null);

  final AuthRepository _repository;
  final DateTime Function() _now;

  /// Whether the user currently has an active verification window.
  bool get isVerified => state != null && _now().isBefore(state!);

  /// Verifies [password] against the backend and caches the returned window.
  Future<void> verifyPassword(String password) async {
    final window = await _repository.verifyPassword(password);
    state = _now().add(window);
  }

  /// Clears any active verification window (e.g. on logout).
  void reset() {
    state = null;
  }
}

final stepUpAuthProvider = StateNotifierProvider<StepUpAuthNotifier, DateTime?>(
  (ref) {
    return StepUpAuthNotifier(ref.watch(authRepositoryProvider));
  },
);
