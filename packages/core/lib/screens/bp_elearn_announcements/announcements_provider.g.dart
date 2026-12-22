// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcements_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$announcementsHash() => r'7881437672a00eff842dcfc46c4d2e9356b5e33e';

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

/// Fetches paginated Brilliant Pala student announcements for [page].
///
/// Copied from [announcements].
@ProviderFor(announcements)
const announcementsProvider = AnnouncementsFamily();

/// Fetches paginated Brilliant Pala student announcements for [page].
///
/// Copied from [announcements].
class AnnouncementsFamily
    extends Family<AsyncValue<PaginatedResponseDto<AnnouncementSummary>>> {
  /// Fetches paginated Brilliant Pala student announcements for [page].
  ///
  /// Copied from [announcements].
  const AnnouncementsFamily();

  /// Fetches paginated Brilliant Pala student announcements for [page].
  ///
  /// Copied from [announcements].
  AnnouncementsProvider call({int page = 1}) {
    return AnnouncementsProvider(page: page);
  }

  @override
  AnnouncementsProvider getProviderOverride(
    covariant AnnouncementsProvider provider,
  ) {
    return call(page: provider.page);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'announcementsProvider';
}

/// Fetches paginated Brilliant Pala student announcements for [page].
///
/// Copied from [announcements].
class AnnouncementsProvider
    extends
        AutoDisposeFutureProvider<PaginatedResponseDto<AnnouncementSummary>> {
  /// Fetches paginated Brilliant Pala student announcements for [page].
  ///
  /// Copied from [announcements].
  AnnouncementsProvider({int page = 1})
    : this._internal(
        (ref) => announcements(ref as AnnouncementsRef, page: page),
        from: announcementsProvider,
        name: r'announcementsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$announcementsHash,
        dependencies: AnnouncementsFamily._dependencies,
        allTransitiveDependencies:
            AnnouncementsFamily._allTransitiveDependencies,
        page: page,
      );

  AnnouncementsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.page,
  }) : super.internal();

  final int page;

  @override
  Override overrideWith(
    FutureOr<PaginatedResponseDto<AnnouncementSummary>> Function(
      AnnouncementsRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AnnouncementsProvider._internal(
        (ref) => create(ref as AnnouncementsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        page: page,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<PaginatedResponseDto<AnnouncementSummary>>
  createElement() {
    return _AnnouncementsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AnnouncementsProvider && other.page == page;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, page.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin AnnouncementsRef
    on AutoDisposeFutureProviderRef<PaginatedResponseDto<AnnouncementSummary>> {
  /// The parameter `page` of this provider.
  int get page;
}

class _AnnouncementsProviderElement
    extends
        AutoDisposeFutureProviderElement<
          PaginatedResponseDto<AnnouncementSummary>
        >
    with AnnouncementsRef {
  _AnnouncementsProviderElement(super.provider);

  @override
  int get page => (origin as AnnouncementsProvider).page;
}

String _$announcementDetailHash() =>
    r'431491680f4fc17ce4062e2ebb5ed784d0a0ff69';

/// Fetches a single student announcement detail by [id].
///
/// Copied from [announcementDetail].
@ProviderFor(announcementDetail)
const announcementDetailProvider = AnnouncementDetailFamily();

/// Fetches a single student announcement detail by [id].
///
/// Copied from [announcementDetail].
class AnnouncementDetailFamily extends Family<AsyncValue<AnnouncementDetail>> {
  /// Fetches a single student announcement detail by [id].
  ///
  /// Copied from [announcementDetail].
  const AnnouncementDetailFamily();

  /// Fetches a single student announcement detail by [id].
  ///
  /// Copied from [announcementDetail].
  AnnouncementDetailProvider call({required String id}) {
    return AnnouncementDetailProvider(id: id);
  }

  @override
  AnnouncementDetailProvider getProviderOverride(
    covariant AnnouncementDetailProvider provider,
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
  String? get name => r'announcementDetailProvider';
}

/// Fetches a single student announcement detail by [id].
///
/// Copied from [announcementDetail].
class AnnouncementDetailProvider
    extends AutoDisposeFutureProvider<AnnouncementDetail> {
  /// Fetches a single student announcement detail by [id].
  ///
  /// Copied from [announcementDetail].
  AnnouncementDetailProvider({required String id})
    : this._internal(
        (ref) => announcementDetail(ref as AnnouncementDetailRef, id: id),
        from: announcementDetailProvider,
        name: r'announcementDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$announcementDetailHash,
        dependencies: AnnouncementDetailFamily._dependencies,
        allTransitiveDependencies:
            AnnouncementDetailFamily._allTransitiveDependencies,
        id: id,
      );

  AnnouncementDetailProvider._internal(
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
    FutureOr<AnnouncementDetail> Function(AnnouncementDetailRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AnnouncementDetailProvider._internal(
        (ref) => create(ref as AnnouncementDetailRef),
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
    return _AnnouncementDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AnnouncementDetailProvider && other.id == id;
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
mixin AnnouncementDetailRef
    on AutoDisposeFutureProviderRef<AnnouncementDetail> {
  /// The parameter `id` of this provider.
  String get id;
}

class _AnnouncementDetailProviderElement
    extends AutoDisposeFutureProviderElement<AnnouncementDetail>
    with AnnouncementDetailRef {
  _AnnouncementDetailProviderElement(super.provider);

  @override
  String get id => (origin as AnnouncementDetailProvider).id;
}

String _$announcementReadActionHash() =>
    r'e49cbb2ea00041fcafdd146eda4e5d1024c957db';

/// Marks a student announcement read and refreshes the announcements list.
///
/// Copied from [AnnouncementReadAction].
@ProviderFor(AnnouncementReadAction)
final announcementReadActionProvider =
    NotifierProvider<AnnouncementReadAction, void>.internal(
      AnnouncementReadAction.new,
      name: r'announcementReadActionProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$announcementReadActionHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$AnnouncementReadAction = Notifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
