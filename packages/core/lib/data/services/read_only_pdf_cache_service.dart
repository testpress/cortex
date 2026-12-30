import 'dart:async';
import 'dart:convert';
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
/// cannot treat the cached file as a plain PDF.
class ReadOnlyPdfCacheService {
  static const int obfuscatedPrefixLength = 1024;
  static const String _cacheDirName = 'readonly_pdfs';

  final FileDownloader _fileDownloader;
  final SentryService _sentryService;
  final Future<bool> Function() _checkInternet;
  final Future<Directory> Function()? _cacheRootDirProvider;

  final Map<String, Future<Uint8List>> _inFlight = {};

  ReadOnlyPdfCacheService({
    required FileDownloader fileDownloader,
    required SentryService sentryService,
    Future<bool> Function()? checkInternet,
    Future<Directory> Function()? cacheRootDirProvider,
  }) : _fileDownloader = fileDownloader,
       _sentryService = sentryService,
       _checkInternet = checkInternet ?? hasInternetConnection,
       _cacheRootDirProvider = cacheRootDirProvider;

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

  /// Symmetrically reverses the first [obfuscatedPrefixLength] bytes.
  ///
  /// Applying the same transform twice restores the original bytes.
  @visibleForTesting
  static Uint8List transformPrefixBytes(Uint8List bytes) {
    final copy = Uint8List.fromList(bytes);
    final count = math.min(obfuscatedPrefixLength, copy.length);
    for (var i = 0; i < count ~/ 2; i++) {
      final j = count - 1 - i;
      final tmp = copy[i];
      copy[i] = copy[j];
      copy[j] = tmp;
    }
    return copy;
  }

  Future<Directory> _getCacheDirectory() async {
    final root = _cacheRootDirProvider != null
        ? await _cacheRootDirProvider()
        : await _fileDownloader.getDirectory(StorageType.internalCache);
    final dir = Directory('${root.path}/$_cacheDirName');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _cacheFileForKey(String cacheKey) async {
    final dir = await _getCacheDirectory();
    return File('${dir.path}/$cacheKey.bin');
  }

  /// Returns de-obfuscated PDF bytes if a non-empty cache entry exists on disk.
  Future<Uint8List?> readCachedBytes({
    required String lessonId,
    required String url,
  }) async {
    final key = buildCacheKey(lessonId: lessonId, url: url);
    try {
      final file = await _cacheFileForKey(key);
      if (!await file.exists()) return null;

      final length = await file.length();
      if (length == 0) {
        await _deleteQuietly(file);
        return null;
      }

      final obfuscated = await file.readAsBytes();
      if (obfuscated.isEmpty) {
        await _deleteQuietly(file);
        return null;
      }

      return transformPrefixBytes(obfuscated);
    } catch (e, st) {
      _sentryService.captureException(
        e,
        stackTrace: st,
        level: AppErrorLevel.warning,
        tags: const {'feature': 'readonly_pdf_cache', 'action': 'read'},
      );
      try {
        await _deleteQuietly(await _cacheFileForKey(key));
      } catch (_) {}
      return null;
    }
  }

  /// Returns cached PDF bytes if available offline, or downloads and caches an
  /// obfuscated copy from [url] when online.
  Future<Uint8List> getOrFetchPdfBytes({
    required String lessonId,
    required String url,
  }) async {
    final cached = await readCachedBytes(lessonId: lessonId, url: url);
    if (cached != null) return cached;

    final key = buildCacheKey(lessonId: lessonId, url: url);
    final existing = _inFlight[key];
    if (existing != null) return existing;

    final future = _fetchAndCache(key: key, url: url);
    _inFlight[key] = future;
    try {
      return await future;
    } finally {
      _inFlight.remove(key);
    }
  }

  Future<Uint8List> _fetchAndCache({
    required String key,
    required String url,
  }) async {
    final isConnected = await _checkInternet();
    if (!isConnected) {
      throw const ApiException(
        'No Internet Connection',
        type: ApiErrorType.noInternet,
      );
    }

    final dir = await _getCacheDirectory();
    final tempDownloadPath =
        '${dir.path}/$key.${DateTime.now().microsecondsSinceEpoch}.dl';

    try {
      try {
        await _fileDownloader.downloadToPath(
          url: url,
          savePath: tempDownloadPath,
          requireAuth: false,
        );
      } on DioException catch (e) {
        throw ApiException.fromDioException(e);
      }

      final rawBytes = await File(tempDownloadPath).readAsBytes();
      if (rawBytes.isEmpty) {
        throw const ApiException(
          'Failed to load PDF document',
          type: ApiErrorType.malformedResponse,
        );
      }

      await _persistObfuscatedBytes(key: key, rawBytes: rawBytes);
      return rawBytes;
    } finally {
      await _deleteQuietly(File(tempDownloadPath));
    }
  }

  Future<void> _persistObfuscatedBytes({
    required String key,
    required Uint8List rawBytes,
  }) async {
    final targetFile = await _cacheFileForKey(key);
    final tempOutFile = File('${targetFile.path}.tmp');
    try {
      final obfuscated = transformPrefixBytes(rawBytes);
      await tempOutFile.writeAsBytes(obfuscated, flush: true);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await tempOutFile.rename(targetFile.path);
    } catch (e, st) {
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

  /// Removes all cached Read-Only PDFs (e.g. on logout).
  Future<void> clearAll() async {
    try {
      final root = _cacheRootDirProvider != null
          ? await _cacheRootDirProvider()
          : await _fileDownloader.getDirectory(StorageType.internalCache);
      final dir = Directory('${root.path}/$_cacheDirName');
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

  Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
