import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:core/data/providers/shared_preferences_provider.dart';

part 'screenshot_block_provider.g.dart';

/// Controls whether app-wide screenshot and screen-sharing blocking is active.
///
/// Defaults to `true` (blocked). Can be toggled via the drawer easter egg
/// and persisted in [SharedPreferences].
@Riverpod(keepAlive: true)
class ScreenshotBlock extends _$ScreenshotBlock {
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
