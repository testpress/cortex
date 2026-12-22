// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bp_elearn_announcement_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$bPElearnAnnouncementDioHash() =>
    r'aa83bf143e2e0ef90df452f04414413adc44f27a';

/// Isolated HTTP client for Brilliant Pala ERP announcement APIs.
///
/// Intentionally separate from the core Testpress `dioProvider` so Testpress
/// JWT headers and `AuthInterceptor` session-expiry handling are never applied
/// to external ERP endpoints (see ADR 0011).
///
/// Copied from [bPElearnAnnouncementDio].
@ProviderFor(bPElearnAnnouncementDio)
final bPElearnAnnouncementDioProvider = AutoDisposeProvider<Dio>.internal(
  bPElearnAnnouncementDio,
  name: r'bPElearnAnnouncementDioProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$bPElearnAnnouncementDioHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BPElearnAnnouncementDioRef = AutoDisposeProviderRef<Dio>;
String _$bPElearnAnnouncementApiServiceHash() =>
    r'67a332f0d950c87af74725efdfb1f7a8828928d4';

/// See also [bPElearnAnnouncementApiService].
@ProviderFor(bPElearnAnnouncementApiService)
final bPElearnAnnouncementApiServiceProvider =
    AutoDisposeProvider<BPElearnAnnouncementApiService>.internal(
      bPElearnAnnouncementApiService,
      name: r'bPElearnAnnouncementApiServiceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$bPElearnAnnouncementApiServiceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BPElearnAnnouncementApiServiceRef =
    AutoDisposeProviderRef<BPElearnAnnouncementApiService>;
String _$bPElearnAnnouncementRepositoryHash() =>
    r'5f9493768cbc00e4b5ddd64b5c251c808627db71';

/// See also [bPElearnAnnouncementRepository].
@ProviderFor(bPElearnAnnouncementRepository)
final bPElearnAnnouncementRepositoryProvider =
    AutoDisposeProvider<BPElearnAnnouncementRepository>.internal(
      bPElearnAnnouncementRepository,
      name: r'bPElearnAnnouncementRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$bPElearnAnnouncementRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BPElearnAnnouncementRepositoryRef =
    AutoDisposeProviderRef<BPElearnAnnouncementRepository>;
String _$bPElearnAnnouncementsHash() =>
    r'979cf33423720c3003ca2365efd0f2cf9b9aa4b9';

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

/// See also [bPElearnAnnouncements].
@ProviderFor(bPElearnAnnouncements)
const bPElearnAnnouncementsProvider = BPElearnAnnouncementsFamily();

/// See also [bPElearnAnnouncements].
class BPElearnAnnouncementsFamily
    extends Family<AsyncValue<BPElearnAnnouncementListResponseDto>> {
  /// See also [bPElearnAnnouncements].
  const BPElearnAnnouncementsFamily();

  /// See also [bPElearnAnnouncements].
  BPElearnAnnouncementsProvider call({
    int page = 1,
    int length = 10,
    int days = 90,
  }) {
    return BPElearnAnnouncementsProvider(
      page: page,
      length: length,
      days: days,
    );
  }

  @override
  BPElearnAnnouncementsProvider getProviderOverride(
    covariant BPElearnAnnouncementsProvider provider,
  ) {
    return call(
      page: provider.page,
      length: provider.length,
      days: provider.days,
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
  String? get name => r'bPElearnAnnouncementsProvider';
}

/// See also [bPElearnAnnouncements].
class BPElearnAnnouncementsProvider
    extends AutoDisposeFutureProvider<BPElearnAnnouncementListResponseDto> {
  /// See also [bPElearnAnnouncements].
  BPElearnAnnouncementsProvider({int page = 1, int length = 10, int days = 90})
    : this._internal(
        (ref) => bPElearnAnnouncements(
          ref as BPElearnAnnouncementsRef,
          page: page,
          length: length,
          days: days,
        ),
        from: bPElearnAnnouncementsProvider,
        name: r'bPElearnAnnouncementsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$bPElearnAnnouncementsHash,
        dependencies: BPElearnAnnouncementsFamily._dependencies,
        allTransitiveDependencies:
            BPElearnAnnouncementsFamily._allTransitiveDependencies,
        page: page,
        length: length,
        days: days,
      );

  BPElearnAnnouncementsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.page,
    required this.length,
    required this.days,
  }) : super.internal();

  final int page;
  final int length;
  final int days;

  @override
  Override overrideWith(
    FutureOr<BPElearnAnnouncementListResponseDto> Function(
      BPElearnAnnouncementsRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: BPElearnAnnouncementsProvider._internal(
        (ref) => create(ref as BPElearnAnnouncementsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        page: page,
        length: length,
        days: days,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<BPElearnAnnouncementListResponseDto>
  createElement() {
    return _BPElearnAnnouncementsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BPElearnAnnouncementsProvider &&
        other.page == page &&
        other.length == length &&
        other.days == days;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, page.hashCode);
    hash = _SystemHash.combine(hash, length.hashCode);
    hash = _SystemHash.combine(hash, days.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BPElearnAnnouncementsRef
    on AutoDisposeFutureProviderRef<BPElearnAnnouncementListResponseDto> {
  /// The parameter `page` of this provider.
  int get page;

  /// The parameter `length` of this provider.
  int get length;

  /// The parameter `days` of this provider.
  int get days;
}

class _BPElearnAnnouncementsProviderElement
    extends
        AutoDisposeFutureProviderElement<BPElearnAnnouncementListResponseDto>
    with BPElearnAnnouncementsRef {
  _BPElearnAnnouncementsProviderElement(super.provider);

  @override
  int get page => (origin as BPElearnAnnouncementsProvider).page;
  @override
  int get length => (origin as BPElearnAnnouncementsProvider).length;
  @override
  int get days => (origin as BPElearnAnnouncementsProvider).days;
}

String _$bPElearnAnnouncementDetailHash() =>
    r'a36de92e5ed34356be76c800b57c63606acafd72';

/// See also [bPElearnAnnouncementDetail].
@ProviderFor(bPElearnAnnouncementDetail)
const bPElearnAnnouncementDetailProvider = BPElearnAnnouncementDetailFamily();

/// See also [bPElearnAnnouncementDetail].
class BPElearnAnnouncementDetailFamily
    extends Family<AsyncValue<BPElearnAnnouncementDetailDto>> {
  /// See also [bPElearnAnnouncementDetail].
  const BPElearnAnnouncementDetailFamily();

  /// See also [bPElearnAnnouncementDetail].
  BPElearnAnnouncementDetailProvider call({required String id}) {
    return BPElearnAnnouncementDetailProvider(id: id);
  }

  @override
  BPElearnAnnouncementDetailProvider getProviderOverride(
    covariant BPElearnAnnouncementDetailProvider provider,
  ) {
    return call(id: provider.id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'bPElearnAnnouncementDetailProvider';
}

/// See also [bPElearnAnnouncementDetail].
class BPElearnAnnouncementDetailProvider
    extends AutoDisposeFutureProvider<BPElearnAnnouncementDetailDto> {
  /// See also [bPElearnAnnouncementDetail].
  BPElearnAnnouncementDetailProvider({required String id})
    : this._internal(
        (ref) => bPElearnAnnouncementDetail(
          ref as BPElearnAnnouncementDetailRef,
          id: id,
        ),
        from: bPElearnAnnouncementDetailProvider,
        name: r'bPElearnAnnouncementDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$bPElearnAnnouncementDetailHash,
        dependencies: BPElearnAnnouncementDetailFamily._dependencies,
        allTransitiveDependencies:
            BPElearnAnnouncementDetailFamily._allTransitiveDependencies,
        id: id,
      );

  BPElearnAnnouncementDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final String id;

  @override
  Override overrideWith(
    FutureOr<BPElearnAnnouncementDetailDto> Function(
      BPElearnAnnouncementDetailRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: BPElearnAnnouncementDetailProvider._internal(
        (ref) => create(ref as BPElearnAnnouncementDetailRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<BPElearnAnnouncementDetailDto>
  createElement() {
    return _BPElearnAnnouncementDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BPElearnAnnouncementDetailProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BPElearnAnnouncementDetailRef
    on AutoDisposeFutureProviderRef<BPElearnAnnouncementDetailDto> {
  /// The parameter `id` of this provider.
  String get id;
}

class _BPElearnAnnouncementDetailProviderElement
    extends AutoDisposeFutureProviderElement<BPElearnAnnouncementDetailDto>
    with BPElearnAnnouncementDetailRef {
  _BPElearnAnnouncementDetailProviderElement(super.provider);

  @override
  String get id => (origin as BPElearnAnnouncementDetailProvider).id;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
