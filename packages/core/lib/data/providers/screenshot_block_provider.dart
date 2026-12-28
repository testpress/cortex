import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'shared_preferences_provider.dart';

/// Controls whether app-wide screenshot and screen-sharing blocking is active.
///
/// Defaults to `true` (blocked). Can be toggled via the drawer version easter egg
/// and persisted in [SharedPreferences].
final screenshotBlockProvider = NotifierProvider<ScreenshotBlockNotifier, bool>(
  ScreenshotBlockNotifier.new,
);

class ScreenshotBlockNotifier extends Notifier<bool> {
  static const String _prefsKey = 'screenshot_block_enabled';

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_prefsKey) ?? true;
  }

  /// Toggles screenshot blocking and persists the new state.
  Future<bool> toggle() async {
    final next = !state;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_prefsKey, next);
    state = next;
    return next;
  }
}
