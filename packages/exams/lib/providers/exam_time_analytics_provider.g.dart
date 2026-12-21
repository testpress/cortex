// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam_time_analytics_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$examTimeAnalyticsHash() => r'ff4c7fd772c4a2db7e8378993a66ebc2bc395343';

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

/// Loads the report after verifying eligibility when a restored route has no
/// review payload.
///
/// Copied from [examTimeAnalytics].
@ProviderFor(examTimeAnalytics)
const examTimeAnalyticsProvider = ExamTimeAnalyticsFamily();

/// Loads the report after verifying eligibility when a restored route has no
/// review payload.
///
/// Copied from [examTimeAnalytics].
class ExamTimeAnalyticsFamily extends Family<AsyncValue<List<ReviewItemDto>?>> {
  /// Loads the report after verifying eligibility when a restored route has no
  /// review payload.
  ///
  /// Copied from [examTimeAnalytics].
  const ExamTimeAnalyticsFamily();

  /// Loads the report after verifying eligibility when a restored route has no
  /// review payload.
  ///
  /// Copied from [examTimeAnalytics].
  ExamTimeAnalyticsProvider call(int attemptId, {String? restoreContentId}) {
    return ExamTimeAnalyticsProvider(
      attemptId,
      restoreContentId: restoreContentId,
    );
  }

  @override
  ExamTimeAnalyticsProvider getProviderOverride(
    covariant ExamTimeAnalyticsProvider provider,
  ) {
    return call(
      provider.attemptId,
      restoreContentId: provider.restoreContentId,
    );
  }

  static final Iterable<ProviderOrFamily> _dependencies = <ProviderOrFamily>[
    examRepositoryProvider,
  ];

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static final Iterable<ProviderOrFamily> _allTransitiveDependencies =
      <ProviderOrFamily>{
        examRepositoryProvider,
        ...?examRepositoryProvider.allTransitiveDependencies,
      };

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'examTimeAnalyticsProvider';
}

/// Loads the report after verifying eligibility when a restored route has no
/// review payload.
///
/// Copied from [examTimeAnalytics].
class ExamTimeAnalyticsProvider
    extends AutoDisposeFutureProvider<List<ReviewItemDto>?> {
  /// Loads the report after verifying eligibility when a restored route has no
  /// review payload.
  ///
  /// Copied from [examTimeAnalytics].
  ExamTimeAnalyticsProvider(int attemptId, {String? restoreContentId})
    : this._internal(
        (ref) => examTimeAnalytics(
          ref as ExamTimeAnalyticsRef,
          attemptId,
          restoreContentId: restoreContentId,
        ),
        from: examTimeAnalyticsProvider,
        name: r'examTimeAnalyticsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$examTimeAnalyticsHash,
        dependencies: ExamTimeAnalyticsFamily._dependencies,
        allTransitiveDependencies:
            ExamTimeAnalyticsFamily._allTransitiveDependencies,
        attemptId: attemptId,
        restoreContentId: restoreContentId,
      );

  ExamTimeAnalyticsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.attemptId,
    required this.restoreContentId,
  }) : super.internal();

  final int attemptId;
  final String? restoreContentId;

  @override
  Override overrideWith(
    FutureOr<List<ReviewItemDto>?> Function(ExamTimeAnalyticsRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ExamTimeAnalyticsProvider._internal(
        (ref) => create(ref as ExamTimeAnalyticsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        attemptId: attemptId,
        restoreContentId: restoreContentId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<ReviewItemDto>?> createElement() {
    return _ExamTimeAnalyticsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ExamTimeAnalyticsProvider &&
        other.attemptId == attemptId &&
        other.restoreContentId == restoreContentId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, attemptId.hashCode);
    hash = _SystemHash.combine(hash, restoreContentId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ExamTimeAnalyticsRef
    on AutoDisposeFutureProviderRef<List<ReviewItemDto>?> {
  /// The parameter `attemptId` of this provider.
  int get attemptId;

  /// The parameter `restoreContentId` of this provider.
  String? get restoreContentId;
}

class _ExamTimeAnalyticsProviderElement
    extends AutoDisposeFutureProviderElement<List<ReviewItemDto>?>
    with ExamTimeAnalyticsRef {
  _ExamTimeAnalyticsProviderElement(super.provider);

  @override
  int get attemptId => (origin as ExamTimeAnalyticsProvider).attemptId;
  @override
  String? get restoreContentId =>
      (origin as ExamTimeAnalyticsProvider).restoreContentId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
