// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'apple_iap_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$isAppleIapPlatformHash() =>
    r'37c87e784886c197cefdc403109f0a92520ec19d';

/// Centralized iOS platform gate for Apple In-App Purchase behavior (ADR 0009).
///
/// Copied from [isAppleIapPlatform].
@ProviderFor(isAppleIapPlatform)
final isAppleIapPlatformProvider = AutoDisposeProvider<bool>.internal(
  isAppleIapPlatform,
  name: r'isAppleIapPlatformProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$isAppleIapPlatformHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef IsAppleIapPlatformRef = AutoDisposeProviderRef<bool>;
String _$appleIapPurchaseControllerHash() =>
    r'ffb0f4f4be1cdb5db43e45f30507589247c3a869';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$AppleIapPurchaseController
    extends BuildlessAutoDisposeNotifier<AppleIapPurchaseState> {
  late final String productSlug;

  AppleIapPurchaseState build(
    String productSlug,
  );
}

/// See also [AppleIapPurchaseController].
@ProviderFor(AppleIapPurchaseController)
const appleIapPurchaseControllerProvider = AppleIapPurchaseControllerFamily();

/// See also [AppleIapPurchaseController].
class AppleIapPurchaseControllerFamily extends Family<AppleIapPurchaseState> {
  /// See also [AppleIapPurchaseController].
  const AppleIapPurchaseControllerFamily();

  /// See also [AppleIapPurchaseController].
  AppleIapPurchaseControllerProvider call(
    String productSlug,
  ) {
    return AppleIapPurchaseControllerProvider(
      productSlug,
    );
  }

  @override
  AppleIapPurchaseControllerProvider getProviderOverride(
    covariant AppleIapPurchaseControllerProvider provider,
  ) {
    return call(
      provider.productSlug,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'appleIapPurchaseControllerProvider';
}

/// See also [AppleIapPurchaseController].
class AppleIapPurchaseControllerProvider
    extends AutoDisposeNotifierProviderImpl<AppleIapPurchaseController,
        AppleIapPurchaseState> {
  /// See also [AppleIapPurchaseController].
  AppleIapPurchaseControllerProvider(
    String productSlug,
  ) : this._internal(
          () => AppleIapPurchaseController()..productSlug = productSlug,
          from: appleIapPurchaseControllerProvider,
          name: r'appleIapPurchaseControllerProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$appleIapPurchaseControllerHash,
          dependencies: AppleIapPurchaseControllerFamily._dependencies,
          allTransitiveDependencies:
              AppleIapPurchaseControllerFamily._allTransitiveDependencies,
          productSlug: productSlug,
        );

  AppleIapPurchaseControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.productSlug,
  }) : super.internal();

  final String productSlug;

  @override
  AppleIapPurchaseState runNotifierBuild(
    covariant AppleIapPurchaseController notifier,
  ) {
    return notifier.build(
      productSlug,
    );
  }

  @override
  Override overrideWith(AppleIapPurchaseController Function() create) {
    return ProviderOverride(
      origin: this,
      override: AppleIapPurchaseControllerProvider._internal(
        () => create()..productSlug = productSlug,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        productSlug: productSlug,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<AppleIapPurchaseController,
      AppleIapPurchaseState> createElement() {
    return _AppleIapPurchaseControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AppleIapPurchaseControllerProvider &&
        other.productSlug == productSlug;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, productSlug.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin AppleIapPurchaseControllerRef
    on AutoDisposeNotifierProviderRef<AppleIapPurchaseState> {
  /// The parameter `productSlug` of this provider.
  String get productSlug;
}

class _AppleIapPurchaseControllerProviderElement
    extends AutoDisposeNotifierProviderElement<AppleIapPurchaseController,
        AppleIapPurchaseState> with AppleIapPurchaseControllerRef {
  _AppleIapPurchaseControllerProviderElement(super.provider);

  @override
  String get productSlug =>
      (origin as AppleIapPurchaseControllerProvider).productSlug;
}

String _$appleIapCatalogHash() => r'128a8564fe6ab79927d80aa113d19aa577de76f3';

/// Caches localized StoreKit [ProductDetails] across Store and Dashboard lists.
///
/// Copied from [AppleIapCatalog].
@ProviderFor(AppleIapCatalog)
final appleIapCatalogProvider =
    NotifierProvider<AppleIapCatalog, Map<String, ProductDetails>>.internal(
  AppleIapCatalog.new,
  name: r'appleIapCatalogProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$appleIapCatalogHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$AppleIapCatalog = Notifier<Map<String, ProductDetails>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
