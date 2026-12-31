import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:core/data/exceptions/api_exception.dart';
import 'package:core/data/services/read_only_pdf_cache_service.dart';
import 'package:core/data/services/sentry_service.dart';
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

class _StubFileDownloader extends FileDownloader {
  _StubFileDownloader() : super(authenticatedDio: Dio());

  int downloadCalls = 0;
  Uint8List payloadToWrite = Uint8List.fromList(
    utf8.encode('%PDF-1.4\n${'A' * 1500}\n%%EOF'),
  );
  Completer<void>? pendingDownload;
  Completer<void>? downloadStarted;

  @override
  Future<String> downloadToPath({
    required String url,
    required String savePath,
    CancelToken? cancelToken,
    void Function(int count, int total)? onReceiveProgress,
    bool requireAuth = false,
  }) async {
    downloadCalls++;
    if (downloadStarted != null && !downloadStarted!.isCompleted) {
      downloadStarted!.complete();
    }
    if (pendingDownload != null) {
      await pendingDownload!.future;
    }
    final file = File(savePath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(payloadToWrite);
    return savePath;
  }
}

void main() {
  late Directory tempRoot;
  late _StubFileDownloader fileDownloader;
  late _StubSentryService sentryService;
  late bool isOnline;
  late ReadOnlyPdfCacheService service;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('readonly_pdf_cache_test');
    fileDownloader = _StubFileDownloader();
    sentryService = _StubSentryService();
    isOnline = true;
    service = ReadOnlyPdfCacheService(
      fileDownloader: fileDownloader,
      sentryService: sentryService,
      checkInternet: () async => isOnline,
      cacheRootDirProvider: () async => tempRoot,
    );
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('ReadOnlyPdfCacheService', () {
    test('canonicalUrlKey and buildCacheKey ignore signed query tokens', () {
      const url1 =
          'https://cdn.example.com/courses/10/notes.pdf?Expires=100&Signature=abc';
      const url2 =
          'https://cdn.example.com/courses/10/notes.pdf?Expires=200&Signature=xyz';
      const otherPath =
          'https://cdn.example.com/courses/10/other.pdf?Expires=200';

      expect(
        ReadOnlyPdfCacheService.buildCacheKey(lessonId: '10', url: url1),
        ReadOnlyPdfCacheService.buildCacheKey(lessonId: '10', url: url2),
      );
      expect(
        ReadOnlyPdfCacheService.buildCacheKey(lessonId: '10', url: url1),
        isNot(ReadOnlyPdfCacheService.buildCacheKey(lessonId: '11', url: url1)),
      );
      expect(
        ReadOnlyPdfCacheService.buildCacheKey(lessonId: '10', url: url1),
        isNot(
          ReadOnlyPdfCacheService.buildCacheKey(lessonId: '10', url: otherPath),
        ),
      );
    });

    test('reversePrefixInPlace mutates prefix in place without extra copy', () {
      final large = Uint8List.fromList(List.generate(1500, (i) => i % 256));
      final originalSnapshot = Uint8List.fromList(large);

      ReadOnlyPdfCacheService.reversePrefixInPlace(large);
      expect(
        large.sublist(0, 1024),
        originalSnapshot.sublist(0, 1024).reversed,
      );
      expect(large.sublist(1024), originalSnapshot.sublist(1024));

      ReadOnlyPdfCacheService.reversePrefixInPlace(large);
      expect(large, originalSnapshot);
    });

    test('transformPrefixBytes reverses first 1024 bytes symmetrically', () {
      final large = Uint8List.fromList(List.generate(1500, (i) => i % 256));
      final obfuscated = ReadOnlyPdfCacheService.transformPrefixBytes(large);

      expect(obfuscated.sublist(0, 1024), large.sublist(0, 1024).reversed);
      expect(obfuscated.sublist(1024), large.sublist(1024));
      expect(ReadOnlyPdfCacheService.transformPrefixBytes(obfuscated), large);

      final small = Uint8List.fromList([1, 2, 3, 4]);
      expect(
        ReadOnlyPdfCacheService.transformPrefixBytes(small),
        Uint8List.fromList([4, 3, 2, 1]),
      );
      expect(
        ReadOnlyPdfCacheService.transformPrefixBytes(
          ReadOnlyPdfCacheService.transformPrefixBytes(small),
        ),
        small,
      );
    });

    test(
      'caches obfuscated PDF on first online fetch and serves offline across URL token refresh',
      () async {
        const onlineUrl =
            'https://cdn.example.com/pdfs/chapter1.pdf?Expires=111&Signature=aaa';
        const offlineUrl =
            'https://cdn.example.com/pdfs/chapter1.pdf?Expires=999&Signature=bbb';

        final firstBytes = await service.getOrFetchPdfBytes(
          lessonId: '42',
          url: onlineUrl,
        );

        expect(firstBytes, fileDownloader.payloadToWrite);
        expect(fileDownloader.downloadCalls, 1);

        final key = ReadOnlyPdfCacheService.buildCacheKey(
          lessonId: '42',
          url: onlineUrl,
        );
        final cachedFile = File('${tempRoot.path}/readonly_pdfs/$key.bin');
        expect(await cachedFile.exists(), isTrue);

        // On-disk bytes must be obfuscated (cannot start with raw %PDF header).
        final diskBytes = await cachedFile.readAsBytes();
        expect(diskBytes, isNot(firstBytes));
        expect(
          utf8.decode(diskBytes.sublist(0, 5), allowMalformed: true),
          isNot('%PDF-'),
        );

        // Re-open while offline with rotated signature query parameters.
        isOnline = false;
        final offlineBytes = await service.getOrFetchPdfBytes(
          lessonId: '42',
          url: offlineUrl,
        );

        expect(offlineBytes, firstBytes);
        expect(fileDownloader.downloadCalls, 1);
      },
    );

    test('throws noInternet when offline and cache is missing', () async {
      isOnline = false;

      await expectLater(
        service.getOrFetchPdfBytes(
          lessonId: '43',
          url: 'https://cdn.example.com/pdfs/missing.pdf',
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiErrorType.noInternet,
          ),
        ),
      );
      expect(fileDownloader.downloadCalls, 0);
    });

    test('deduplicates concurrent fetches for the same cache key', () async {
      fileDownloader.pendingDownload = Completer<void>();
      const url = 'https://cdn.example.com/pdfs/concurrent.pdf';

      final f1 = service.getOrFetchPdfBytes(lessonId: '44', url: url);
      final f2 = service.getOrFetchPdfBytes(lessonId: '44', url: url);

      await pumpEventQueue();
      fileDownloader.pendingDownload!.complete();

      final results = await Future.wait([f1, f2]);
      expect(results[0], fileDownloader.payloadToWrite);
      expect(results[1], fileDownloader.payloadToWrite);
      expect(fileDownloader.downloadCalls, 1);
    });

    test('discards empty cache file and re-fetches when online', () async {
      const url = 'https://cdn.example.com/pdfs/corrupt.pdf';
      final key = ReadOnlyPdfCacheService.buildCacheKey(
        lessonId: '45',
        url: url,
      );
      final cacheFile = File('${tempRoot.path}/readonly_pdfs/$key.bin');
      await cacheFile.parent.create(recursive: true);
      await cacheFile.writeAsBytes(const []);

      final bytes = await service.getOrFetchPdfBytes(lessonId: '45', url: url);

      expect(bytes, fileDownloader.payloadToWrite);
      expect(fileDownloader.downloadCalls, 1);
      expect(await cacheFile.length(), greaterThan(0));
    });

    test('clearAll deletes cached Read-Only PDF files', () async {
      const url = 'https://cdn.example.com/pdfs/logout.pdf';
      await service.getOrFetchPdfBytes(lessonId: '46', url: url);

      final cacheDir = Directory('${tempRoot.path}/readonly_pdfs');
      expect(await cacheDir.exists(), isTrue);

      await service.clearAll();
      expect(await cacheDir.exists(), isFalse);
      expect(await service.readCachedBytes(lessonId: '46', url: url), isNull);
    });

    test(
      'refreshes expired entry when online and keeps serving stale entry offline',
      () async {
        var fakeNow = DateTime(2026, 12, 1, 10);
        final ttlService = ReadOnlyPdfCacheService(
          fileDownloader: fileDownloader,
          sentryService: sentryService,
          checkInternet: () async => isOnline,
          cacheRootDirProvider: () async => tempRoot,
          maxAge: const Duration(days: 7),
          now: () => fakeNow,
        );

        const url = 'https://cdn.example.com/pdfs/updated.pdf';
        final v1Bytes = Uint8List.fromList(
          utf8.encode('%PDF-1.4\nv1-${'B' * 1200}\n%%EOF'),
        );
        final v2Bytes = Uint8List.fromList(
          utf8.encode('%PDF-1.4\nv2-${'C' * 1200}\n%%EOF'),
        );
        fileDownloader.payloadToWrite = v1Bytes;

        final initial = await ttlService.getOrFetchPdfBytes(
          lessonId: '47',
          url: url,
        );
        expect(initial, v1Bytes);
        expect(fileDownloader.downloadCalls, 1);

        // Advance past maxAge while offline: stale cached copy stays readable.
        fakeNow = fakeNow.add(const Duration(days: 8));
        isOnline = false;
        final offlineExpired = await ttlService.getOrFetchPdfBytes(
          lessonId: '47',
          url: url,
        );
        expect(offlineExpired, v1Bytes);
        expect(fileDownloader.downloadCalls, 1);

        // Come back online: expired entry refreshes to latest server bytes.
        isOnline = true;
        fileDownloader.payloadToWrite = v2Bytes;
        final refreshed = await ttlService.getOrFetchPdfBytes(
          lessonId: '47',
          url: url,
        );
        expect(refreshed, v2Bytes);
        expect(fileDownloader.downloadCalls, 2);
      },
    );

    test('evicts oldest entries when cache exceeds maxCacheBytes', () async {
      var fakeNow = DateTime(2026, 12, 1, 10);
      final payloadSize = fileDownloader.payloadToWrite.length;
      final boundedService = ReadOnlyPdfCacheService(
        fileDownloader: fileDownloader,
        sentryService: sentryService,
        checkInternet: () async => isOnline,
        cacheRootDirProvider: () async => tempRoot,
        // Allows at most 2 entries; adding a 3rd evicts the oldest one.
        maxCacheBytes: payloadSize * 2,
        now: () => fakeNow,
      );

      await boundedService.getOrFetchPdfBytes(
        lessonId: '1',
        url: 'https://cdn.example.com/1.pdf',
      );
      fakeNow = fakeNow.add(const Duration(seconds: 5));
      await boundedService.getOrFetchPdfBytes(
        lessonId: '2',
        url: 'https://cdn.example.com/2.pdf',
      );
      fakeNow = fakeNow.add(const Duration(seconds: 5));
      await boundedService.getOrFetchPdfBytes(
        lessonId: '3',
        url: 'https://cdn.example.com/3.pdf',
      );

      expect(
        await boundedService.readCachedBytes(
          lessonId: '1',
          url: 'https://cdn.example.com/1.pdf',
        ),
        isNull,
      );
      expect(
        await boundedService.readCachedBytes(
          lessonId: '2',
          url: 'https://cdn.example.com/2.pdf',
        ),
        isNotNull,
      );
      expect(
        await boundedService.readCachedBytes(
          lessonId: '3',
          url: 'https://cdn.example.com/3.pdf',
        ),
        isNotNull,
      );
    });

    test(
      'evicts least-recently-read PDF first (LRU) when a cached PDF is reopened',
      () async {
        var fakeNow = DateTime(2026, 12, 1, 10);
        final payloadSize = fileDownloader.payloadToWrite.length;
        final lruService = ReadOnlyPdfCacheService(
          fileDownloader: fileDownloader,
          sentryService: sentryService,
          checkInternet: () async => isOnline,
          cacheRootDirProvider: () async => tempRoot,
          maxCacheBytes: payloadSize * 2,
          now: () => fakeNow,
        );

        await lruService.getOrFetchPdfBytes(
          lessonId: '1',
          url: 'https://cdn.example.com/1.pdf',
        );
        fakeNow = fakeNow.add(const Duration(seconds: 5));
        await lruService.getOrFetchPdfBytes(
          lessonId: '2',
          url: 'https://cdn.example.com/2.pdf',
        );

        // Re-open lesson 1 so lesson 2 becomes least recently read.
        fakeNow = fakeNow.add(const Duration(seconds: 5));
        await lruService.getOrFetchPdfBytes(
          lessonId: '1',
          url: 'https://cdn.example.com/1.pdf',
        );

        fakeNow = fakeNow.add(const Duration(seconds: 5));
        await lruService.getOrFetchPdfBytes(
          lessonId: '3',
          url: 'https://cdn.example.com/3.pdf',
        );

        expect(
          await lruService.readCachedBytes(
            lessonId: '1',
            url: 'https://cdn.example.com/1.pdf',
          ),
          isNotNull,
        );
        expect(
          await lruService.readCachedBytes(
            lessonId: '2',
            url: 'https://cdn.example.com/2.pdf',
          ),
          isNull,
        );
        expect(
          await lruService.readCachedBytes(
            lessonId: '3',
            url: 'https://cdn.example.com/3.pdf',
          ),
          isNotNull,
        );
      },
    );

    test(
      'clearAll invalidates in-flight download so logout is not leaked back to disk',
      () async {
        fileDownloader.downloadStarted = Completer<void>();
        fileDownloader.pendingDownload = Completer<void>();
        const url = 'https://cdn.example.com/pdfs/inflight-logout.pdf';

        final pendingFetch = service.getOrFetchPdfBytes(
          lessonId: '48',
          url: url,
        );
        await fileDownloader.downloadStarted!.future;

        await service.clearAll();
        fileDownloader.pendingDownload!.complete();
        await pendingFetch;

        final cacheDir = Directory('${tempRoot.path}/readonly_pdfs');
        expect(await cacheDir.exists(), isFalse);
        expect(await service.readCachedBytes(lessonId: '48', url: url), isNull);
      },
    );

    test(
      'sweeps orphaned .dl and .tmp files during cache maintenance',
      () async {
        final cacheDir = Directory('${tempRoot.path}/readonly_pdfs');
        await cacheDir.create(recursive: true);
        final orphanDl = File('${cacheDir.path}/deadbeef.12345.dl');
        final orphanTmp = File('${cacheDir.path}/deadbeef.bin.tmp');
        await orphanDl.writeAsBytes(const [1, 2, 3]);
        await orphanTmp.writeAsBytes(const [4, 5, 6]);

        await service.getOrFetchPdfBytes(
          lessonId: '49',
          url: 'https://cdn.example.com/pdfs/fresh.pdf',
        );

        expect(await orphanDl.exists(), isFalse);
        expect(await orphanTmp.exists(), isFalse);
      },
    );
  });
}
