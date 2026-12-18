// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_exam_history_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$customExamHistoryHash() => r'18cc1559d4b4fa154c3f39dc4294bf9aa132c74c';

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

abstract class _$CustomExamHistory
    extends BuildlessAutoDisposeAsyncNotifier<List<CustomExamAttemptDto>> {
  late final String courseId;

  FutureOr<List<CustomExamAttemptDto>> build(String courseId);
}

/// See also [CustomExamHistory].
@ProviderFor(CustomExamHistory)
const customExamHistoryProvider = CustomExamHistoryFamily();

/// See also [CustomExamHistory].
class CustomExamHistoryFamily
    extends Family<AsyncValue<List<CustomExamAttemptDto>>> {
  /// See also [CustomExamHistory].
  const CustomExamHistoryFamily();

  /// See also [CustomExamHistory].
  CustomExamHistoryProvider call(String courseId) {
    return CustomExamHistoryProvider(courseId);
  }

  @override
  CustomExamHistoryProvider getProviderOverride(
    covariant CustomExamHistoryProvider provider,
  ) {
    return call(provider.courseId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'customExamHistoryProvider';
}

/// See also [CustomExamHistory].
class CustomExamHistoryProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          CustomExamHistory,
          List<CustomExamAttemptDto>
        > {
  /// See also [CustomExamHistory].
  CustomExamHistoryProvider(String courseId)
    : this._internal(
        () => CustomExamHistory()..courseId = courseId,
        from: customExamHistoryProvider,
        name: r'customExamHistoryProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$customExamHistoryHash,
        dependencies: CustomExamHistoryFamily._dependencies,
        allTransitiveDependencies:
            CustomExamHistoryFamily._allTransitiveDependencies,
        courseId: courseId,
      );

  CustomExamHistoryProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.courseId,
  }) : super.internal();

  final String courseId;

  @override
  FutureOr<List<CustomExamAttemptDto>> runNotifierBuild(
    covariant CustomExamHistory notifier,
  ) {
    return notifier.build(courseId);
  }

  @override
  Override overrideWith(CustomExamHistory Function() create) {
    return ProviderOverride(
      origin: this,
      override: CustomExamHistoryProvider._internal(
        () => create()..courseId = courseId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        courseId: courseId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<
    CustomExamHistory,
    List<CustomExamAttemptDto>
  >
  createElement() {
    return _CustomExamHistoryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CustomExamHistoryProvider && other.courseId == courseId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, courseId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CustomExamHistoryRef
    on AutoDisposeAsyncNotifierProviderRef<List<CustomExamAttemptDto>> {
  /// The parameter `courseId` of this provider.
  String get courseId;
}

class _CustomExamHistoryProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          CustomExamHistory,
          List<CustomExamAttemptDto>
        >
    with CustomExamHistoryRef {
  _CustomExamHistoryProviderElement(super.provider);

  @override
  String get courseId => (origin as CustomExamHistoryProvider).courseId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
