import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'screenshot_block_provider.g.dart';

/// Controls whether app-wide screenshot and screen-sharing blocking is active.
///
/// Defaults to `true` (blocked) on every app launch. Can be temporarily toggled
/// via the drawer easter egg for the current session.
@Riverpod(keepAlive: true)
class ScreenshotBlock extends _$ScreenshotBlock {
  @override
  bool build() => true;

  /// Toggles screenshot blocking for the current session.
  bool toggle() {
    state = !state;
    return state;
  }
}
