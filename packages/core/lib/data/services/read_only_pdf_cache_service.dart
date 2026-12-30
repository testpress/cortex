import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../network/file_downloader.dart';
import '../../network/network_utils.dart';
import 'sentry_service.dart';

final readOnlyPdfCacheServiceProvider = Provider<ReadOnlyPdfCacheService>((
  ref,
) {
  final fileDownloader = ref.watch(fileDownloaderProvider);
  final sentryService = ref.watch(sentryServiceProvider);
  return ReadOnlyPdfCacheService(
    fileDownloader: fileDownloader,
    sentryService: sentryService,
  );
});

/// Caches Read-Only Mode PDF lessons (`allowDownload == false`) inside
/// app-private internal storage so students can re-open them offline.
///
/// Mirrors the legacy Android SDK (`PDFDownloadManager` +
/// `FileEncryptAndDecryptUtil`) by storing files in internal storage and
/// reversing the first [obfuscatedPrefixLength] bytes on disk so external tools
/// cannot treat the cached file as a plain PDF. Prefix reversal is obfuscation
/// only — not cryptographic encryption or a security boundary.
class ReadOnlyPdfCacheService {
  static const int obfuscatedPrefixLength = 1024;
  static const int defaultMaxCacheBytes = 200 * 1024 * 1024;
  static const Duration defaultMaxAge = Duration(days: 7);
  static const String _cacheDirName = 'readonly_pdfs';

  final FileDownloader _fileDownloader;
  final SentryService _sentryService;
  final Future<bool> Function() _checkInternet;
  final Future<Directory> Function()? _cacheRootDirProvider;
  final int _maxCacheBytes;
  final Duration _maxAge;
  final DateTime Function() _now;

  final Map<String, Future<Uint8List>> _inFlight = {};
  final Map<String, DateTime> _lastAccessed = {};
  int _clearGeneration = 0;

  ReadOnlyPdfCacheService({
    required FileDownloader fileDownloader,
    required SentryService sentryService,
    Future<bool> Function()? checkInternet,
    Future<Directory> Function()? cacheRootDirProvider,
    int maxCacheBytes = defaultMaxCacheBytes,
    Duration maxAge = defaultMaxAge,
    DateTime Function()? now,
  }) : assert(maxCacheBytes > 0),
       _fileDownloader = fileDownloader,
       _sentryService = sentryService,
       _checkInternet = checkInternet ?? hasInternetConnection,
       _cacheRootDirProvider = cacheRootDirProvider,
       _maxCacheBytes = maxCacheBytes,
       _maxAge = maxAge,
       _now = now ?? DateTime.now;

  /// Strips query parameters and fragments from signed CDN URLs so refreshed
  /// pre-signed tokens resolve to the same cached PDF entry.
  static String canonicalUrlKey(String url) {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
      return '${uri.scheme}://${uri.host}${uri.path}';
    }
    return url;
  }

  /// Derives a collision-safe SHA-256 cache key for a Read-Only PDF lesson.
  static String buildCacheKey({required String lessonId, required String url}) {
    final payload = '$lessonId|${canonicalUrlKey(url)}';
    return sha256.convert(utf8.encode(payload)).toString();
  }

  /// Reverses the first [obfuscatedPrefixLength] bytes of [bytes] in place.
  ///
  /// Applying this operation twice restores the original bytes. This is
  /// lightweight obfuscation only (not encryption or a security boundary).
  @visibleForTesting
  static void reversePrefixInPlace(Uint8List bytes) {
    final count = math.min(obfuscatedPrefixLength, bytes.length);
    for (var i = 0; i < count ~/ 2; i++) {
      final j = count - 1 - i;
      final tmp = bytes[i];
      bytes[i] = bytes[j];
      bytes[j] = tmp;
    }
  }

  /// Returns a new [Uint8List] with the first [obfuscatedPrefixLength] bytes reversed.
  @visibleForTesting
  static Uint8List transformPrefixBytes(Uint8List bytes) {
    final copy = Uint8List.fromList(bytes);
    reversePrefixInPlace(copy);
    return copy;
  }

  Future<Directory> _cacheRoot() async {
    final root = _cacheRootDirProvider != null
        ? await _cacheRootDirProvider()
        : await _fileDownloader.getDirectory(StorageType.internalCache);
    return Directory('${root.path}/$_cacheDirName');
  }

  Future<Directory> _getCacheDirectory() async {
    final dir = await _cacheRoot();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _cacheFileForKey(String cacheKey) async {
    final dir = await _cacheRoot();
    return File('${dir.path}/$cacheKey.bin');
  }

  /// Returns de-obfuscated PDF bytes if a non-empty cache entry exists on disk.
  Future<Uint8List?> readCachedBytes({
    required String lessonId,
    required String url,
  }) async {
    final key = buildCacheKey(lessonId: lessonId, url: url);
    final entry = await _readCachedEntry(key);
    return entry?.bytes;
  }

  Future<({Uint8List bytes, bool isExpired})?> _readCachedEntry(
    String key,
  ) async {
    try {
      final file = await _cacheFileForKey(key);
      final stat = await file.stat();
      if (stat.type == FileSystemEntityType.notFound) return null;

      if (stat.size <= 0) {
        _lastAccessed.remove(file.path);
        await _deleteQuietly(file);
        return null;
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        _lastAccessed.remove(file.path);
        await _deleteQuietly(file);
        return null;
      }

      final now = _now();
      reversePrefixInPlace(bytes);
      _lastAccessed[file.path] = now;
      final isExpired = now.difference(stat.modified) > _maxAge;
      return (bytes: bytes, isExpired: isExpired);
    } catch (e, st) {
      _sentryService.captureException(
        e,
        stackTrace: st,
        level: AppErrorLevel.warning,
        tags: const {'feature': 'readonly_pdf_cache', 'action': 'read'},
      );
      try {
        await _deleteQuietly(await _cacheFileForKey(key));
      } catch (cleanupError, cleanupStack) {
        dev.log(
          'Failed to clean up corrupt Read-Only PDF cache entry: $key',
          name: 'ReadOnlyPdfCacheService',
          error: cleanupError,
          stackTrace: cleanupStack,
        );
      }
      return null;
    }
  }

  /// Returns cached PDF bytes if fresh (or offline with an existing cache copy),
  /// otherwise downloads and caches an obfuscated copy from [url] when online.
  Future<Uint8List> getOrFetchPdfBytes({
    required String lessonId,
    required String url,
  }) async {
    final generation = _clearGeneration;
    final key = buildCacheKey(lessonId: lessonId, url: url);
    final cached = await _readCachedEntry(key);
    if (cached != null && !cached.isExpired) {
      return cached.bytes;
    }

    final existing = _inFlight[key];
    if (existing != null) return existing;

    final future = _fetchAndCache(
      key: key,
      url: url,
      generation: generation,
      fallbackBytes: cached?.bytes,
    );
    _inFlight[key] = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlight[key], future)) {
        _inFlight.remove(key);
      }
    }
  }

  Future<Uint8List> _fetchAndCache({
    required String key,
    required String url,
    required int generation,
    Uint8List? fallbackBytes,
  }) async {
    final isConnected = await _checkInternet();
    if (!isConnected) {
      if (fallbackBytes != null) {
        return fallbackBytes;
      }
      throw const ApiException(
        'No Internet Connection',
        type: ApiErrorType.noInternet,
      );
    }

    final dir = await _getCacheDirectory();
    final tempDownloadPath =
        '${dir.path}/$key.${_now().microsecondsSinceEpoch}.dl';

    try {
      try {
        await _fileDownloader.downloadToPath(
          url: url,
          savePath: tempDownloadPath,
          requireAuth: false,
        );
      } on DioException catch (e, st) {
        if (fallbackBytes != null) {
          _sentryService.captureException(
            e,
            stackTrace: st,
            level: AppErrorLevel.warning,
            tags: const {'feature': 'readonly_pdf_cache', 'action': 'refresh'},
          );
          return fallbackBytes;
        }
        throw ApiException.fromDioException(e);
      }

      final rawBytes = await File(tempDownloadPath).readAsBytes();
      if (rawBytes.isEmpty) {
        if (fallbackBytes != null) {
          return fallbackBytes;
        }
        throw const ApiException(
          'Failed to load PDF document',
          type: ApiErrorType.malformedResponse,
        );
      }

      if (generation == _clearGeneration) {
        await _persistObfuscatedBytes(
          key: key,
          rawBytes: rawBytes,
          generation: generation,
        );
      }
      return rawBytes;
    } finally {
      await _deleteQuietly(File(tempDownloadPath));
      if (generation != _clearGeneration) {
        await _deleteEmptyDirQuietly(dir);
      }
    }
  }

  Future<void> _persistObfuscatedBytes({
    required String key,
    required Uint8List rawBytes,
    required int generation,
  }) async {
    if (generation != _clearGeneration) return;

    await _getCacheDirectory();
    final targetFile = await _cacheFileForKey(key);
    final tempOutFile = File('${targetFile.path}.tmp');
    var reversed = false;
    try {
      // Mutate prefix in place to avoid allocating a second multi-MB buffer.
      reversePrefixInPlace(rawBytes);
      reversed = true;
      await tempOutFile.writeAsBytes(rawBytes, flush: true);
      reversePrefixInPlace(rawBytes);
      reversed = false;

      if (generation != _clearGeneration) {
        await _deleteQuietly(tempOutFile);
        return;
      }

      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await tempOutFile.rename(targetFile.path);
      if (generation != _clearGeneration) {
        _lastAccessed.remove(targetFile.path);
        await _deleteQuietly(targetFile);
        return;
      }
      final persistedAt = _now();
      await targetFile.setLastModified(persistedAt);
      _lastAccessed[targetFile.path] = persistedAt;
      await _evictIfNeeded(protectedPath: targetFile.path);
    } catch (e, st) {
      if (reversed) {
        reversePrefixInPlace(rawBytes);
      }
      // Cache persistence is best-effort once bytes are downloaded so an
      // online viewer is never blocked by a transient storage error.
      _sentryService.captureException(
        e,
        stackTrace: st,
        level: AppErrorLevel.warning,
        tags: const {'feature': 'readonly_pdf_cache', 'action': 'write'},
      );
      await _deleteQuietly(tempOutFile);
    }
  }

  Future<void> _evictIfNeeded({required String protectedPath}) async {
    try {
      final dir = await _cacheRoot();
      if (!await dir.exists()) return;

      final now = _now();
      var totalBytes = 0;
      final candidates =
          <({File file, int size, DateTime lastUsed, bool isExpired})>[];

      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File) continue;
        final fileName = entity.uri.pathSegments.last;
        if (fileName.endsWith('.dl') || fileName.endsWith('.tmp')) {
          final fileKey = fileName.split('.').first;
          if (!_inFlight.containsKey(fileKey)) {
            await _deleteQuietly(entity);
          }
          continue;
        }
        if (!fileName.endsWith('.bin')) continue;

        final stat = await entity.stat();
        if (stat.type == FileSystemEntityType.notFound) continue;
        totalBytes += stat.size;
        if (entity.path == protectedPath) continue;
        candidates.add((
          file: entity,
          size: stat.size,
          lastUsed: _lastAccessed[entity.path] ?? stat.modified,
          isExpired: now.difference(stat.modified) > _maxAge,
        ));
      }

      if (totalBytes <= _maxCacheBytes) return;

      candidates.sort((a, b) {
        if (a.isExpired != b.isExpired) {
          return a.isExpired ? -1 : 1;
        }
        return a.lastUsed.compareTo(b.lastUsed);
      });

      for (final entry in candidates) {
        if (totalBytes <= _maxCacheBytes) break;
        _lastAccessed.remove(entry.file.path);
        await _deleteQuietly(entry.file);
        totalBytes -= entry.size;
      }
    } catch (e, st) {
      _sentryService.captureException(
        e,
        stackTrace: st,
        level: AppErrorLevel.warning,
        tags: const {'feature': 'readonly_pdf_cache', 'action': 'evict'},
      );
    }
  }

  /// Removes all cached Read-Only PDFs (e.g. on logout).
  Future<void> clearAll() async {
    _clearGeneration++;
    _inFlight.clear();
    _lastAccessed.clear();
    try {
      final dir = await _cacheRoot();
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (e, st) {
      _sentryService.captureException(
        e,
        stackTrace: st,
        level: AppErrorLevel.warning,
        tags: const {'feature': 'readonly_pdf_cache', 'action': 'clearAll'},
      );
    }
  }

  Future<void> _deleteEmptyDirQuietly(Directory dir) async {
    try {
      if (await dir.exists() && await dir.list(followLinks: false).isEmpty) {
        await dir.delete();
      }
    } catch (e, st) {
      dev.log(
        'Failed to remove empty Read-Only PDF cache directory: ${dir.path}',
        name: 'ReadOnlyPdfCacheService',
        error: e,
        stackTrace: st,
      );
    }
  }

  Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e, st) {
      dev.log(
        'Failed to delete Read-Only PDF file: ${file.path}',
        name: 'ReadOnlyPdfCacheService',
        error: e,
        stackTrace: st,
      );
    }
  }
}
