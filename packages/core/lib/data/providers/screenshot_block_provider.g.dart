// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screenshot_block_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$screenshotBlockHash() => r'30e62e1612d40e6be21e97cd9ffe7962bc9c5532';

/// Controls whether app-wide screenshot and screen-sharing blocking is active.
///
/// Defaults to `true` (blocked) on every app launch. Can be temporarily toggled
/// via the drawer easter egg for the current session.
///
/// Copied from [ScreenshotBlock].
@ProviderFor(ScreenshotBlock)
final screenshotBlockProvider =
    NotifierProvider<ScreenshotBlock, bool>.internal(
      ScreenshotBlock.new,
      name: r'screenshotBlockProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$screenshotBlockHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ScreenshotBlock = Notifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
