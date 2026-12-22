// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bp_elearn_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$bPElearnExamApiServiceHash() =>
    r'3a98a78c35f141d4088435998b718b6dc6aa6b47';

/// See also [bPElearnExamApiService].
@ProviderFor(bPElearnExamApiService)
final bPElearnExamApiServiceProvider =
    AutoDisposeProvider<BPElearnExamApiService>.internal(
      bPElearnExamApiService,
      name: r'bPElearnExamApiServiceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$bPElearnExamApiServiceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BPElearnExamApiServiceRef =
    AutoDisposeProviderRef<BPElearnExamApiService>;
String _$bPElearnExamRepositoryHash() =>
    r'a3f0b880ee1954a9320ef8e1fa09f6e7872b53a4';

/// See also [bPElearnExamRepository].
@ProviderFor(bPElearnExamRepository)
final bPElearnExamRepositoryProvider =
    AutoDisposeProvider<BPElearnExamRepository>.internal(
      bPElearnExamRepository,
      name: r'bPElearnExamRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$bPElearnExamRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BPElearnExamRepositoryRef =
    AutoDisposeProviderRef<BPElearnExamRepository>;
String _$bPElearnModelExamResultsHash() =>
    r'0a64cd5c02e3b3b72b34f94aed7b33a4ccf26624';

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

/// See also [bPElearnModelExamResults].
@ProviderFor(bPElearnModelExamResults)
const bPElearnModelExamResultsProvider = BPElearnModelExamResultsFamily();

/// See also [bPElearnModelExamResults].
class BPElearnModelExamResultsFamily
    extends Family<AsyncValue<BPElearnPaginatedResponseDto>> {
  /// See also [bPElearnModelExamResults].
  const BPElearnModelExamResultsFamily();

  /// See also [bPElearnModelExamResults].
  BPElearnModelExamResultsProvider call({
    required int page,
    required int limit,
  }) {
    return BPElearnModelExamResultsProvider(page: page, limit: limit);
  }

  @override
  BPElearnModelExamResultsProvider getProviderOverride(
    covariant BPElearnModelExamResultsProvider provider,
  ) {
    return call(page: provider.page, limit: provider.limit);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'bPElearnModelExamResultsProvider';
}

/// See also [bPElearnModelExamResults].
class BPElearnModelExamResultsProvider
    extends AutoDisposeFutureProvider<BPElearnPaginatedResponseDto> {
  /// See also [bPElearnModelExamResults].
  BPElearnModelExamResultsProvider({required int page, required int limit})
    : this._internal(
        (ref) => bPElearnModelExamResults(
          ref as BPElearnModelExamResultsRef,
          page: page,
          limit: limit,
        ),
        from: bPElearnModelExamResultsProvider,
        name: r'bPElearnModelExamResultsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$bPElearnModelExamResultsHash,
        dependencies: BPElearnModelExamResultsFamily._dependencies,
        allTransitiveDependencies:
            BPElearnModelExamResultsFamily._allTransitiveDependencies,
        page: page,
        limit: limit,
      );

  BPElearnModelExamResultsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.page,
    required this.limit,
  }) : super.internal();

  final int page;
  final int limit;

  @override
  Override overrideWith(
    FutureOr<BPElearnPaginatedResponseDto> Function(
      BPElearnModelExamResultsRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: BPElearnModelExamResultsProvider._internal(
        (ref) => create(ref as BPElearnModelExamResultsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        page: page,
        limit: limit,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<BPElearnPaginatedResponseDto>
  createElement() {
    return _BPElearnModelExamResultsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BPElearnModelExamResultsProvider &&
        other.page == page &&
        other.limit == limit;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, page.hashCode);
    hash = _SystemHash.combine(hash, limit.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BPElearnModelExamResultsRef
    on AutoDisposeFutureProviderRef<BPElearnPaginatedResponseDto> {
  /// The parameter `page` of this provider.
  int get page;

  /// The parameter `limit` of this provider.
  int get limit;
}

class _BPElearnModelExamResultsProviderElement
    extends AutoDisposeFutureProviderElement<BPElearnPaginatedResponseDto>
    with BPElearnModelExamResultsRef {
  _BPElearnModelExamResultsProviderElement(super.provider);

  @override
  int get page => (origin as BPElearnModelExamResultsProvider).page;
  @override
  int get limit => (origin as BPElearnModelExamResultsProvider).limit;
}

String _$bPElearnWeeklyExamResultsHash() =>
    r'ef86185316d886cee8214dae95bc94aa0a861e4d';

/// See also [bPElearnWeeklyExamResults].
@ProviderFor(bPElearnWeeklyExamResults)
const bPElearnWeeklyExamResultsProvider = BPElearnWeeklyExamResultsFamily();

/// See also [bPElearnWeeklyExamResults].
class BPElearnWeeklyExamResultsFamily
    extends Family<AsyncValue<BPElearnPaginatedResponseDto>> {
  /// See also [bPElearnWeeklyExamResults].
  const BPElearnWeeklyExamResultsFamily();

  /// See also [bPElearnWeeklyExamResults].
  BPElearnWeeklyExamResultsProvider call({
    required int page,
    required int limit,
  }) {
    return BPElearnWeeklyExamResultsProvider(page: page, limit: limit);
  }

  @override
  BPElearnWeeklyExamResultsProvider getProviderOverride(
    covariant BPElearnWeeklyExamResultsProvider provider,
  ) {
    return call(page: provider.page, limit: provider.limit);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'bPElearnWeeklyExamResultsProvider';
}

/// See also [bPElearnWeeklyExamResults].
class BPElearnWeeklyExamResultsProvider
    extends AutoDisposeFutureProvider<BPElearnPaginatedResponseDto> {
  /// See also [bPElearnWeeklyExamResults].
  BPElearnWeeklyExamResultsProvider({required int page, required int limit})
    : this._internal(
        (ref) => bPElearnWeeklyExamResults(
          ref as BPElearnWeeklyExamResultsRef,
          page: page,
          limit: limit,
        ),
        from: bPElearnWeeklyExamResultsProvider,
        name: r'bPElearnWeeklyExamResultsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$bPElearnWeeklyExamResultsHash,
        dependencies: BPElearnWeeklyExamResultsFamily._dependencies,
        allTransitiveDependencies:
            BPElearnWeeklyExamResultsFamily._allTransitiveDependencies,
        page: page,
        limit: limit,
      );

  BPElearnWeeklyExamResultsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.page,
    required this.limit,
  }) : super.internal();

  final int page;
  final int limit;

  @override
  Override overrideWith(
    FutureOr<BPElearnPaginatedResponseDto> Function(
      BPElearnWeeklyExamResultsRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: BPElearnWeeklyExamResultsProvider._internal(
        (ref) => create(ref as BPElearnWeeklyExamResultsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        page: page,
        limit: limit,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<BPElearnPaginatedResponseDto>
  createElement() {
    return _BPElearnWeeklyExamResultsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BPElearnWeeklyExamResultsProvider &&
        other.page == page &&
        other.limit == limit;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, page.hashCode);
    hash = _SystemHash.combine(hash, limit.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BPElearnWeeklyExamResultsRef
    on AutoDisposeFutureProviderRef<BPElearnPaginatedResponseDto> {
  /// The parameter `page` of this provider.
  int get page;

  /// The parameter `limit` of this provider.
  int get limit;
}

class _BPElearnWeeklyExamResultsProviderElement
    extends AutoDisposeFutureProviderElement<BPElearnPaginatedResponseDto>
    with BPElearnWeeklyExamResultsRef {
  _BPElearnWeeklyExamResultsProviderElement(super.provider);

  @override
  int get page => (origin as BPElearnWeeklyExamResultsProvider).page;
  @override
  int get limit => (origin as BPElearnWeeklyExamResultsProvider).limit;
}

String _$bPElearnAnnouncementsHash() =>
    r'923f5520552b242cb39c46fc69de409b3d80c1ce';

/// See also [bPElearnAnnouncements].
@ProviderFor(bPElearnAnnouncements)
const bPElearnAnnouncementsProvider = BPElearnAnnouncementsFamily();

/// See also [bPElearnAnnouncements].
class BPElearnAnnouncementsFamily extends Family<AsyncValue<AnnouncementPage>> {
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
    extends AutoDisposeFutureProvider<AnnouncementPage> {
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
    FutureOr<AnnouncementPage> Function(BPElearnAnnouncementsRef provider)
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
  AutoDisposeFutureProviderElement<AnnouncementPage> createElement() {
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
    on AutoDisposeFutureProviderRef<AnnouncementPage> {
  /// The parameter `page` of this provider.
  int get page;

  /// The parameter `length` of this provider.
  int get length;

  /// The parameter `days` of this provider.
  int get days;
}

class _BPElearnAnnouncementsProviderElement
    extends AutoDisposeFutureProviderElement<AnnouncementPage>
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
    r'7aa8cc6a0eaade8a8c3553ad2c194c949d57f469';

/// See also [bPElearnAnnouncementDetail].
@ProviderFor(bPElearnAnnouncementDetail)
const bPElearnAnnouncementDetailProvider = BPElearnAnnouncementDetailFamily();

/// See also [bPElearnAnnouncementDetail].
class BPElearnAnnouncementDetailFamily
    extends Family<AsyncValue<AnnouncementDetail>> {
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
    extends AutoDisposeFutureProvider<AnnouncementDetail> {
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
    FutureOr<AnnouncementDetail> Function(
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
  AutoDisposeFutureProviderElement<AnnouncementDetail> createElement() {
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
    on AutoDisposeFutureProviderRef<AnnouncementDetail> {
  /// The parameter `id` of this provider.
  String get id;
}

class _BPElearnAnnouncementDetailProviderElement
    extends AutoDisposeFutureProviderElement<AnnouncementDetail>
    with BPElearnAnnouncementDetailRef {
  _BPElearnAnnouncementDetailProviderElement(super.provider);

  @override
  String get id => (origin as BPElearnAnnouncementDetailProvider).id;
}

String _$bPElearnAnnouncementReadActionHash() =>
    r'74589143e6148cb7fe153d6968cd6604779e1733';

/// Marks a student announcement read and refreshes the announcements list.
///
/// Copied from [BPElearnAnnouncementReadAction].
@ProviderFor(BPElearnAnnouncementReadAction)
final bPElearnAnnouncementReadActionProvider =
    NotifierProvider<BPElearnAnnouncementReadAction, void>.internal(
      BPElearnAnnouncementReadAction.new,
      name: r'bPElearnAnnouncementReadActionProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$bPElearnAnnouncementReadActionHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BPElearnAnnouncementReadAction = Notifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
