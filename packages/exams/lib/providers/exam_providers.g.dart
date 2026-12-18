// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$onlineExamLessonHash() => r'777564a41b73533b5cead61eb820b4742aa22faa';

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

/// Waits for current settings so a stale timer mode cannot change a resume.
///
/// Copied from [onlineExamLesson].
@ProviderFor(onlineExamLesson)
const onlineExamLessonProvider = OnlineExamLessonFamily();

/// Waits for current settings so a stale timer mode cannot change a resume.
///
/// Copied from [onlineExamLesson].
class OnlineExamLessonFamily extends Family<AsyncValue<LessonDto?>> {
  /// Waits for current settings so a stale timer mode cannot change a resume.
  ///
  /// Copied from [onlineExamLesson].
  const OnlineExamLessonFamily();

  /// Waits for current settings so a stale timer mode cannot change a resume.
  ///
  /// Copied from [onlineExamLesson].
  OnlineExamLessonProvider call(String lessonId) {
    return OnlineExamLessonProvider(lessonId);
  }

  @override
  OnlineExamLessonProvider getProviderOverride(
    covariant OnlineExamLessonProvider provider,
  ) {
    return call(provider.lessonId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'onlineExamLessonProvider';
}

/// Waits for current settings so a stale timer mode cannot change a resume.
///
/// Copied from [onlineExamLesson].
class OnlineExamLessonProvider extends AutoDisposeFutureProvider<LessonDto?> {
  /// Waits for current settings so a stale timer mode cannot change a resume.
  ///
  /// Copied from [onlineExamLesson].
  OnlineExamLessonProvider(String lessonId)
    : this._internal(
        (ref) => onlineExamLesson(ref as OnlineExamLessonRef, lessonId),
        from: onlineExamLessonProvider,
        name: r'onlineExamLessonProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$onlineExamLessonHash,
        dependencies: OnlineExamLessonFamily._dependencies,
        allTransitiveDependencies:
            OnlineExamLessonFamily._allTransitiveDependencies,
        lessonId: lessonId,
      );

  OnlineExamLessonProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.lessonId,
  }) : super.internal();

  final String lessonId;

  @override
  Override overrideWith(
    FutureOr<LessonDto?> Function(OnlineExamLessonRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: OnlineExamLessonProvider._internal(
        (ref) => create(ref as OnlineExamLessonRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        lessonId: lessonId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<LessonDto?> createElement() {
    return _OnlineExamLessonProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is OnlineExamLessonProvider && other.lessonId == lessonId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, lessonId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin OnlineExamLessonRef on AutoDisposeFutureProviderRef<LessonDto?> {
  /// The parameter `lessonId` of this provider.
  String get lessonId;
}

class _OnlineExamLessonProviderElement
    extends AutoDisposeFutureProviderElement<LessonDto?>
    with OnlineExamLessonRef {
  _OnlineExamLessonProviderElement(super.provider);

  @override
  String get lessonId => (origin as OnlineExamLessonProvider).lessonId;
}

String _$examRepositoryHash() => r'cdab22c65e3e9bc890d35caf1d4f19ff1bb8ee65';

/// Repository provider for exam-specific operations.
/// Repository provider for exam-specific operations.
///
/// Copied from [examRepository].
@ProviderFor(examRepository)
final examRepositoryProvider = Provider<ExamRepository>.internal(
  examRepository,
  name: r'examRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$examRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ExamRepositoryRef = ProviderRef<ExamRepository>;
String _$offlineExamRepositoryFactoryHash() =>
    r'7b944c436c596a49ad8f95abc4b4faea83abe9d3';

/// See also [offlineExamRepositoryFactory].
@ProviderFor(offlineExamRepositoryFactory)
const offlineExamRepositoryFactoryProvider =
    OfflineExamRepositoryFactoryFamily();

/// See also [offlineExamRepositoryFactory].
class OfflineExamRepositoryFactoryFamily
    extends Family<AsyncValue<OfflineExamRepository>> {
  /// See also [offlineExamRepositoryFactory].
  const OfflineExamRepositoryFactoryFamily();

  /// See also [offlineExamRepositoryFactory].
  OfflineExamRepositoryFactoryProvider call(String contentId) {
    return OfflineExamRepositoryFactoryProvider(contentId);
  }

  @override
  OfflineExamRepositoryFactoryProvider getProviderOverride(
    covariant OfflineExamRepositoryFactoryProvider provider,
  ) {
    return call(provider.contentId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'offlineExamRepositoryFactoryProvider';
}

/// See also [offlineExamRepositoryFactory].
class OfflineExamRepositoryFactoryProvider
    extends AutoDisposeFutureProvider<OfflineExamRepository> {
  /// See also [offlineExamRepositoryFactory].
  OfflineExamRepositoryFactoryProvider(String contentId)
    : this._internal(
        (ref) => offlineExamRepositoryFactory(
          ref as OfflineExamRepositoryFactoryRef,
          contentId,
        ),
        from: offlineExamRepositoryFactoryProvider,
        name: r'offlineExamRepositoryFactoryProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$offlineExamRepositoryFactoryHash,
        dependencies: OfflineExamRepositoryFactoryFamily._dependencies,
        allTransitiveDependencies:
            OfflineExamRepositoryFactoryFamily._allTransitiveDependencies,
        contentId: contentId,
      );

  OfflineExamRepositoryFactoryProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.contentId,
  }) : super.internal();

  final String contentId;

  @override
  Override overrideWith(
    FutureOr<OfflineExamRepository> Function(
      OfflineExamRepositoryFactoryRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: OfflineExamRepositoryFactoryProvider._internal(
        (ref) => create(ref as OfflineExamRepositoryFactoryRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        contentId: contentId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<OfflineExamRepository> createElement() {
    return _OfflineExamRepositoryFactoryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is OfflineExamRepositoryFactoryProvider &&
        other.contentId == contentId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, contentId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin OfflineExamRepositoryFactoryRef
    on AutoDisposeFutureProviderRef<OfflineExamRepository> {
  /// The parameter `contentId` of this provider.
  String get contentId;
}

class _OfflineExamRepositoryFactoryProviderElement
    extends AutoDisposeFutureProviderElement<OfflineExamRepository>
    with OfflineExamRepositoryFactoryRef {
  _OfflineExamRepositoryFactoryProviderElement(super.provider);

  @override
  String get contentId =>
      (origin as OfflineExamRepositoryFactoryProvider).contentId;
}

String _$offlineExamDownloadHash() =>
    r'8fdb2580693beb43d641fcd2560d0433152bac64';

/// Streams the SQLite download record for a specific exam.
///
/// Copied from [offlineExamDownload].
@ProviderFor(offlineExamDownload)
const offlineExamDownloadProvider = OfflineExamDownloadFamily();

/// Streams the SQLite download record for a specific exam.
///
/// Copied from [offlineExamDownload].
class OfflineExamDownloadFamily
    extends Family<AsyncValue<OfflineExamDownloadsTableData?>> {
  /// Streams the SQLite download record for a specific exam.
  ///
  /// Copied from [offlineExamDownload].
  const OfflineExamDownloadFamily();

  /// Streams the SQLite download record for a specific exam.
  ///
  /// Copied from [offlineExamDownload].
  OfflineExamDownloadProvider call(String contentId) {
    return OfflineExamDownloadProvider(contentId);
  }

  @override
  OfflineExamDownloadProvider getProviderOverride(
    covariant OfflineExamDownloadProvider provider,
  ) {
    return call(provider.contentId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'offlineExamDownloadProvider';
}

/// Streams the SQLite download record for a specific exam.
///
/// Copied from [offlineExamDownload].
class OfflineExamDownloadProvider
    extends AutoDisposeStreamProvider<OfflineExamDownloadsTableData?> {
  /// Streams the SQLite download record for a specific exam.
  ///
  /// Copied from [offlineExamDownload].
  OfflineExamDownloadProvider(String contentId)
    : this._internal(
        (ref) => offlineExamDownload(ref as OfflineExamDownloadRef, contentId),
        from: offlineExamDownloadProvider,
        name: r'offlineExamDownloadProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$offlineExamDownloadHash,
        dependencies: OfflineExamDownloadFamily._dependencies,
        allTransitiveDependencies:
            OfflineExamDownloadFamily._allTransitiveDependencies,
        contentId: contentId,
      );

  OfflineExamDownloadProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.contentId,
  }) : super.internal();

  final String contentId;

  @override
  Override overrideWith(
    Stream<OfflineExamDownloadsTableData?> Function(
      OfflineExamDownloadRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: OfflineExamDownloadProvider._internal(
        (ref) => create(ref as OfflineExamDownloadRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        contentId: contentId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<OfflineExamDownloadsTableData?>
  createElement() {
    return _OfflineExamDownloadProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is OfflineExamDownloadProvider && other.contentId == contentId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, contentId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin OfflineExamDownloadRef
    on AutoDisposeStreamProviderRef<OfflineExamDownloadsTableData?> {
  /// The parameter `contentId` of this provider.
  String get contentId;
}

class _OfflineExamDownloadProviderElement
    extends AutoDisposeStreamProviderElement<OfflineExamDownloadsTableData?>
    with OfflineExamDownloadRef {
  _OfflineExamDownloadProviderElement(super.provider);

  @override
  String get contentId => (origin as OfflineExamDownloadProvider).contentId;
}

String _$examAttemptsHash() => r'698ad78d688258faa461f487e8eaa0e49d30bd63';

/// Fetches attempt history for an exam.
///
/// Copied from [examAttempts].
@ProviderFor(examAttempts)
const examAttemptsProvider = ExamAttemptsFamily();

/// Fetches attempt history for an exam.
///
/// Copied from [examAttempts].
class ExamAttemptsFamily extends Family<AsyncValue<List<AttemptDto>>> {
  /// Fetches attempt history for an exam.
  ///
  /// Copied from [examAttempts].
  const ExamAttemptsFamily();

  /// Fetches attempt history for an exam.
  ///
  /// Copied from [examAttempts].
  ExamAttemptsProvider call(String attemptsUrl) {
    return ExamAttemptsProvider(attemptsUrl);
  }

  @override
  ExamAttemptsProvider getProviderOverride(
    covariant ExamAttemptsProvider provider,
  ) {
    return call(provider.attemptsUrl);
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
  String? get name => r'examAttemptsProvider';
}

/// Fetches attempt history for an exam.
///
/// Copied from [examAttempts].
class ExamAttemptsProvider extends AutoDisposeFutureProvider<List<AttemptDto>> {
  /// Fetches attempt history for an exam.
  ///
  /// Copied from [examAttempts].
  ExamAttemptsProvider(String attemptsUrl)
    : this._internal(
        (ref) => examAttempts(ref as ExamAttemptsRef, attemptsUrl),
        from: examAttemptsProvider,
        name: r'examAttemptsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$examAttemptsHash,
        dependencies: ExamAttemptsFamily._dependencies,
        allTransitiveDependencies:
            ExamAttemptsFamily._allTransitiveDependencies,
        attemptsUrl: attemptsUrl,
      );

  ExamAttemptsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.attemptsUrl,
  }) : super.internal();

  final String attemptsUrl;

  @override
  Override overrideWith(
    FutureOr<List<AttemptDto>> Function(ExamAttemptsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ExamAttemptsProvider._internal(
        (ref) => create(ref as ExamAttemptsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        attemptsUrl: attemptsUrl,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<AttemptDto>> createElement() {
    return _ExamAttemptsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ExamAttemptsProvider && other.attemptsUrl == attemptsUrl;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, attemptsUrl.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ExamAttemptsRef on AutoDisposeFutureProviderRef<List<AttemptDto>> {
  /// The parameter `attemptsUrl` of this provider.
  String get attemptsUrl;
}

class _ExamAttemptsProviderElement
    extends AutoDisposeFutureProviderElement<List<AttemptDto>>
    with ExamAttemptsRef {
  _ExamAttemptsProviderElement(super.provider);

  @override
  String get attemptsUrl => (origin as ExamAttemptsProvider).attemptsUrl;
}

String _$examQuestionLanguageHash() =>
    r'cb8906fd3ca2d83f66aad7ab7ee8fb6d8c530bfd';

abstract class _$ExamQuestionLanguage
    extends
        BuildlessAutoDisposeNotifier<
          ({String? selected, Map<String, String> labels})
        > {
  late final String testId;

  ({String? selected, Map<String, String> labels}) build(String testId);
}

/// The prescreen and its player route share this display preference.
///
/// Copied from [ExamQuestionLanguage].
@ProviderFor(ExamQuestionLanguage)
const examQuestionLanguageProvider = ExamQuestionLanguageFamily();

/// The prescreen and its player route share this display preference.
///
/// Copied from [ExamQuestionLanguage].
class ExamQuestionLanguageFamily
    extends Family<({String? selected, Map<String, String> labels})> {
  /// The prescreen and its player route share this display preference.
  ///
  /// Copied from [ExamQuestionLanguage].
  const ExamQuestionLanguageFamily();

  /// The prescreen and its player route share this display preference.
  ///
  /// Copied from [ExamQuestionLanguage].
  ExamQuestionLanguageProvider call(String testId) {
    return ExamQuestionLanguageProvider(testId);
  }

  @override
  ExamQuestionLanguageProvider getProviderOverride(
    covariant ExamQuestionLanguageProvider provider,
  ) {
    return call(provider.testId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'examQuestionLanguageProvider';
}

/// The prescreen and its player route share this display preference.
///
/// Copied from [ExamQuestionLanguage].
class ExamQuestionLanguageProvider
    extends
        AutoDisposeNotifierProviderImpl<
          ExamQuestionLanguage,
          ({String? selected, Map<String, String> labels})
        > {
  /// The prescreen and its player route share this display preference.
  ///
  /// Copied from [ExamQuestionLanguage].
  ExamQuestionLanguageProvider(String testId)
    : this._internal(
        () => ExamQuestionLanguage()..testId = testId,
        from: examQuestionLanguageProvider,
        name: r'examQuestionLanguageProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$examQuestionLanguageHash,
        dependencies: ExamQuestionLanguageFamily._dependencies,
        allTransitiveDependencies:
            ExamQuestionLanguageFamily._allTransitiveDependencies,
        testId: testId,
      );

  ExamQuestionLanguageProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.testId,
  }) : super.internal();

  final String testId;

  @override
  ({String? selected, Map<String, String> labels}) runNotifierBuild(
    covariant ExamQuestionLanguage notifier,
  ) {
    return notifier.build(testId);
  }

  @override
  Override overrideWith(ExamQuestionLanguage Function() create) {
    return ProviderOverride(
      origin: this,
      override: ExamQuestionLanguageProvider._internal(
        () => create()..testId = testId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        testId: testId,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<
    ExamQuestionLanguage,
    ({String? selected, Map<String, String> labels})
  >
  createElement() {
    return _ExamQuestionLanguageProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ExamQuestionLanguageProvider && other.testId == testId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, testId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ExamQuestionLanguageRef
    on
        AutoDisposeNotifierProviderRef<
          ({String? selected, Map<String, String> labels})
        > {
  /// The parameter `testId` of this provider.
  String get testId;
}

class _ExamQuestionLanguageProviderElement
    extends
        AutoDisposeNotifierProviderElement<
          ExamQuestionLanguage,
          ({String? selected, Map<String, String> labels})
        >
    with ExamQuestionLanguageRef {
  _ExamQuestionLanguageProviderElement(super.provider);

  @override
  String get testId => (origin as ExamQuestionLanguageProvider).testId;
}

String _$examAttemptHash() => r'9756ef1ff429e3b541dd2f14475110941bef956b';

/// Notifier that manages the active exam attempt lifecycle.
///
/// Copied from [ExamAttempt].
@ProviderFor(ExamAttempt)
final examAttemptProvider =
    AutoDisposeNotifierProvider<ExamAttempt, ExamAttemptState>.internal(
      ExamAttempt.new,
      name: r'examAttemptProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$examAttemptHash,
      dependencies: <ProviderOrFamily>[examRepositoryProvider],
      allTransitiveDependencies: <ProviderOrFamily>{
        examRepositoryProvider,
        ...?examRepositoryProvider.allTransitiveDependencies,
      },
    );

typedef _$ExamAttempt = AutoDisposeNotifier<ExamAttemptState>;
String _$examSyncMetadataHash() => r'fd00ee17ef2b17e986488a634e5b00d0d352b726';

/// See also [ExamSyncMetadata].
@ProviderFor(ExamSyncMetadata)
final examSyncMetadataProvider =
    NotifierProvider<ExamSyncMetadata, DateTime?>.internal(
      ExamSyncMetadata.new,
      name: r'examSyncMetadataProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$examSyncMetadataHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ExamSyncMetadata = Notifier<DateTime?>;
String _$examListHash() => r'821ffab00a4f8511321118b3c972cde890594f5e';

/// Notifier that manages the exam-specific course list and its independent sync state.
///
/// Copied from [ExamList].
@ProviderFor(ExamList)
final examListProvider =
    AutoDisposeStreamNotifierProvider<ExamList, List<CourseDto>>.internal(
      ExamList.new,
      name: r'examListProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$examListHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ExamList = AutoDisposeStreamNotifier<List<CourseDto>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
