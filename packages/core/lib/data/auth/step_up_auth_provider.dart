import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'auth_provider.dart';

part 'step_up_auth_provider.g.dart';

@riverpod
DateTime Function() stepUpAuthClock(Ref ref) => DateTime.now;

/// Tracks whether the signed-in user has recently confirmed their password
/// for protected actions (such as opening the Discussion Forum).
@Riverpod(keepAlive: true)
class StepUpAuth extends _$StepUpAuth {
  @override
  DateTime? build() => null;

  /// Whether the user currently has an active verification window.
  bool get isVerified {
    final verifiedUntil = state;
    if (verifiedUntil == null) return false;
    return ref.read(stepUpAuthClockProvider)().isBefore(verifiedUntil);
  }

  /// Verifies [password] against the backend and caches the returned window.
  Future<void> verifyPassword(String password) async {
    final window = await ref
        .read(authRepositoryProvider)
        .verifyPassword(password);
    state = ref.read(stepUpAuthClockProvider)().add(window);
  }

  /// Clears any active verification window (e.g. on logout).
  void reset() {
    state = null;
  }
}
