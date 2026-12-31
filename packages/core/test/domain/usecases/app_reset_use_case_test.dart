import 'dart:async';

import 'package:core/data/db/app_database.dart';
import 'package:core/data/repositories/downloads_repository.dart';
import 'package:core/data/services/read_only_pdf_cache_service.dart';
import 'package:core/data/services/sentry_service.dart';
import 'package:core/domain/usecases/app_reset_use_case.dart';
import 'package:core/network/file_downloader.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubSentryService extends SentryService {
  final List<Object> capturedExceptions = [];

  @override
  Future<void> captureException(
    dynamic exception, {
    Map<String, dynamic>? contexts,
    AppErrorLevel? level,
    dynamic stackTrace,
    Map<String, String>? tags,
    bool bypassFilter = false,
  }) async {
    capturedExceptions.add(exception as Object);
  }
}

class _StubReadOnlyPdfCacheService extends ReadOnlyPdfCacheService {
  _StubReadOnlyPdfCacheService()
    : super(
        fileDownloader: FileDownloader(authenticatedDio: Dio()),
        sentryService: _StubSentryService(),
      );

  int clearAllCalls = 0;

  @override
  Future<void> clearAll() async {
    clearAllCalls++;
  }
}

class _FakeDownloadsRepository implements DownloadsRepository {
  bool shouldThrow = false;
  int purgeCalls = 0;

  @override
  Future<void> purgeAllDownloads() async {
    purgeCalls++;
    if (shouldThrow) {
      throw StateError('purgeAllDownloads failed');
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeDownloadsRepository downloadsRepository;
  late _StubSentryService sentryService;
  late _StubReadOnlyPdfCacheService readOnlyCacheService;
  late AppResetUseCase useCase;

  setUp(() {
    downloadsRepository = _FakeDownloadsRepository();
    sentryService = _StubSentryService();
    readOnlyCacheService = _StubReadOnlyPdfCacheService();
    useCase = AppResetUseCase(
      Completer<AppDatabase>().future,
      downloadsRepository,
      sentryService,
      readOnlyPdfCacheService: readOnlyCacheService,
    );
  });

  group('AppResetUseCase.purgeDownloads', () {
    test('clears Read-Only PDF cache alongside downloads purge', () async {
      await useCase.purgeDownloads();

      expect(downloadsRepository.purgeCalls, 1);
      expect(readOnlyCacheService.clearAllCalls, 1);
      expect(sentryService.capturedExceptions, isEmpty);
    });

    test(
      'still clears Read-Only PDF cache when purgeAllDownloads throws',
      () async {
        downloadsRepository.shouldThrow = true;

        await useCase.purgeDownloads();

        expect(downloadsRepository.purgeCalls, 1);
        expect(readOnlyCacheService.clearAllCalls, 1);
        expect(sentryService.capturedExceptions, hasLength(1));
      },
    );
  });
}
