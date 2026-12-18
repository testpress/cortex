// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filtered_lessons_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$filteredLessonsHash() => r'd3711bd0dc7091f8692995bb26c2566598ad1aaa';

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

abstract class _$FilteredLessons
    extends BuildlessAutoDisposeNotifier<FilteredLessonsState> {
  late final String courseId;
  late final String? chapterId;
  late final String? type;

  FilteredLessonsState build(
    String courseId, {
    String? chapterId,
    String? type,
  });
}

/// See also [FilteredLessons].
@ProviderFor(FilteredLessons)
const filteredLessonsProvider = FilteredLessonsFamily();

/// See also [FilteredLessons].
class FilteredLessonsFamily extends Family<FilteredLessonsState> {
  /// See also [FilteredLessons].
  const FilteredLessonsFamily();

  /// See also [FilteredLessons].
  FilteredLessonsProvider call(
    String courseId, {
    String? chapterId,
    String? type,
  }) {
    return FilteredLessonsProvider(
      courseId,
      chapterId: chapterId,
      type: type,
    );
  }

  @override
  FilteredLessonsProvider getProviderOverride(
    covariant FilteredLessonsProvider provider,
  ) {
    return call(
      provider.courseId,
      chapterId: provider.chapterId,
      type: provider.type,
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
  String? get name => r'filteredLessonsProvider';
}

/// See also [FilteredLessons].
class FilteredLessonsProvider extends AutoDisposeNotifierProviderImpl<
    FilteredLessons, FilteredLessonsState> {
  /// See also [FilteredLessons].
  FilteredLessonsProvider(
    String courseId, {
    String? chapterId,
    String? type,
  }) : this._internal(
          () => FilteredLessons()
            ..courseId = courseId
            ..chapterId = chapterId
            ..type = type,
          from: filteredLessonsProvider,
          name: r'filteredLessonsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$filteredLessonsHash,
          dependencies: FilteredLessonsFamily._dependencies,
          allTransitiveDependencies:
              FilteredLessonsFamily._allTransitiveDependencies,
          courseId: courseId,
          chapterId: chapterId,
          type: type,
        );

  FilteredLessonsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.courseId,
    required this.chapterId,
    required this.type,
  }) : super.internal();

  final String courseId;
  final String? chapterId;
  final String? type;

  @override
  FilteredLessonsState runNotifierBuild(
    covariant FilteredLessons notifier,
  ) {
    return notifier.build(
      courseId,
      chapterId: chapterId,
      type: type,
    );
  }

  @override
  Override overrideWith(FilteredLessons Function() create) {
    return ProviderOverride(
      origin: this,
      override: FilteredLessonsProvider._internal(
        () => create()
          ..courseId = courseId
          ..chapterId = chapterId
          ..type = type,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        courseId: courseId,
        chapterId: chapterId,
        type: type,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<FilteredLessons, FilteredLessonsState>
      createElement() {
    return _FilteredLessonsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FilteredLessonsProvider &&
        other.courseId == courseId &&
        other.chapterId == chapterId &&
        other.type == type;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, courseId.hashCode);
    hash = _SystemHash.combine(hash, chapterId.hashCode);
    hash = _SystemHash.combine(hash, type.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin FilteredLessonsRef
    on AutoDisposeNotifierProviderRef<FilteredLessonsState> {
  /// The parameter `courseId` of this provider.
  String get courseId;

  /// The parameter `chapterId` of this provider.
  String? get chapterId;

  /// The parameter `type` of this provider.
  String? get type;
}

class _FilteredLessonsProviderElement
    extends AutoDisposeNotifierProviderElement<FilteredLessons,
        FilteredLessonsState> with FilteredLessonsRef {
  _FilteredLessonsProviderElement(super.provider);

  @override
  String get courseId => (origin as FilteredLessonsProvider).courseId;
  @override
  String? get chapterId => (origin as FilteredLessonsProvider).chapterId;
  @override
  String? get type => (origin as FilteredLessonsProvider).type;
}

String _$folderContentSearchHash() =>
    r'69a5d8ea417202134f5abef904f1874db5861cc5';

abstract class _$FolderContentSearch
    extends BuildlessAutoDisposeNotifier<FilteredLessonsState> {
  late final String courseId;
  late final String? chapterId;
  late final String? type;
  late final String query;

  FilteredLessonsState build(
    String courseId, {
    String? chapterId,
    String? type,
    required String query,
  });
}

/// See also [FolderContentSearch].
@ProviderFor(FolderContentSearch)
const folderContentSearchProvider = FolderContentSearchFamily();

/// See also [FolderContentSearch].
class FolderContentSearchFamily extends Family<FilteredLessonsState> {
  /// See also [FolderContentSearch].
  const FolderContentSearchFamily();

  /// See also [FolderContentSearch].
  FolderContentSearchProvider call(
    String courseId, {
    String? chapterId,
    String? type,
    required String query,
  }) {
    return FolderContentSearchProvider(
      courseId,
      chapterId: chapterId,
      type: type,
      query: query,
    );
  }

  @override
  FolderContentSearchProvider getProviderOverride(
    covariant FolderContentSearchProvider provider,
  ) {
    return call(
      provider.courseId,
      chapterId: provider.chapterId,
      type: provider.type,
      query: provider.query,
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
  String? get name => r'folderContentSearchProvider';
}

/// See also [FolderContentSearch].
class FolderContentSearchProvider extends AutoDisposeNotifierProviderImpl<
    FolderContentSearch, FilteredLessonsState> {
  /// See also [FolderContentSearch].
  FolderContentSearchProvider(
    String courseId, {
    String? chapterId,
    String? type,
    required String query,
  }) : this._internal(
          () => FolderContentSearch()
            ..courseId = courseId
            ..chapterId = chapterId
            ..type = type
            ..query = query,
          from: folderContentSearchProvider,
          name: r'folderContentSearchProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$folderContentSearchHash,
          dependencies: FolderContentSearchFamily._dependencies,
          allTransitiveDependencies:
              FolderContentSearchFamily._allTransitiveDependencies,
          courseId: courseId,
          chapterId: chapterId,
          type: type,
          query: query,
        );

  FolderContentSearchProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.courseId,
    required this.chapterId,
    required this.type,
    required this.query,
  }) : super.internal();

  final String courseId;
  final String? chapterId;
  final String? type;
  final String query;

  @override
  FilteredLessonsState runNotifierBuild(
    covariant FolderContentSearch notifier,
  ) {
    return notifier.build(
      courseId,
      chapterId: chapterId,
      type: type,
      query: query,
    );
  }

  @override
  Override overrideWith(FolderContentSearch Function() create) {
    return ProviderOverride(
      origin: this,
      override: FolderContentSearchProvider._internal(
        () => create()
          ..courseId = courseId
          ..chapterId = chapterId
          ..type = type
          ..query = query,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        courseId: courseId,
        chapterId: chapterId,
        type: type,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<FolderContentSearch, FilteredLessonsState>
      createElement() {
    return _FolderContentSearchProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FolderContentSearchProvider &&
        other.courseId == courseId &&
        other.chapterId == chapterId &&
        other.type == type &&
        other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, courseId.hashCode);
    hash = _SystemHash.combine(hash, chapterId.hashCode);
    hash = _SystemHash.combine(hash, type.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin FolderContentSearchRef
    on AutoDisposeNotifierProviderRef<FilteredLessonsState> {
  /// The parameter `courseId` of this provider.
  String get courseId;

  /// The parameter `chapterId` of this provider.
  String? get chapterId;

  /// The parameter `type` of this provider.
  String? get type;

  /// The parameter `query` of this provider.
  String get query;
}

class _FolderContentSearchProviderElement
    extends AutoDisposeNotifierProviderElement<FolderContentSearch,
        FilteredLessonsState> with FolderContentSearchRef {
  _FolderContentSearchProviderElement(super.provider);

  @override
  String get courseId => (origin as FolderContentSearchProvider).courseId;
  @override
  String? get chapterId => (origin as FolderContentSearchProvider).chapterId;
  @override
  String? get type => (origin as FolderContentSearchProvider).type;
  @override
  String get query => (origin as FolderContentSearchProvider).query;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
