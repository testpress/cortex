// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'initialization_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$appInitializationHash() => r'd2d0fc23714acfbd2374bef2fa7b06ea7bee7e3e';

/// Provider that handles app-wide data initialization and refresh logic.
/// This prevents side effects within UI-driven data providers.
///
/// Copied from [appInitialization].
@ProviderFor(appInitialization)
final appInitializationProvider = FutureProvider<void>.internal(
  appInitialization,
  name: r'appInitializationProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$appInitializationHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AppInitializationRef = FutureProviderRef<void>;
String _$appleIapRecoveryCoordinatorHash() =>
    r'b3aecced955b158b592c5f7f7d230222dbb9ecd1';

/// Coordinates Apple IAP startup recovery and invalidates store/course
/// entitlements when transactions are restored.
///
/// Copied from [appleIapRecoveryCoordinator].
@ProviderFor(appleIapRecoveryCoordinator)
final appleIapRecoveryCoordinatorProvider = Provider<void>.internal(
  appleIapRecoveryCoordinator,
  name: r'appleIapRecoveryCoordinatorProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$appleIapRecoveryCoordinatorHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AppleIapRecoveryCoordinatorRef = ProviderRef<void>;
String _$settingsInitializationHash() =>
    r'62d1a5c1509c57bc1f66aa588ac39fd8831194d9';

/// See also [settingsInitialization].
@ProviderFor(settingsInitialization)
final settingsInitializationProvider = FutureProvider<void>.internal(
  settingsInitialization,
  name: r'settingsInitializationProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$settingsInitializationHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SettingsInitializationRef = FutureProviderRef<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
