import 'dart:async';

import 'package:core/core.dart';
import 'package:courses/utils/external_payment_link_launcher.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _RecordingSentryService extends SentryService {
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

class _StubUrlLauncherPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  Completer<bool>? pendingLaunch;
  bool result = true;
  Object? error;
  final List<String> launchedUrls = [];

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launchedUrls.add(url);
    if (pendingLaunch != null) {
      return pendingLaunch!.future;
    }
    if (error != null) {
      throw error!;
    }
    return result;
  }
}

void main() {
  late UrlLauncherPlatform originalLauncher;
  late _StubUrlLauncherPlatform stubLauncher;
  late _RecordingSentryService sentryService;

  const productWithLink = ProductDto(
    id: 1,
    title: 'UPSC Course',
    slug: 'upsc-course',
    price: '1000.00',
    courses: [372],
    paymentLink: 'https://wa.me/918982068851?text=Hi',
  );

  const productWithoutLink = ProductDto(
    id: 2,
    title: 'Standard Course',
    slug: 'standard-course',
    price: '1000.00',
    courses: [372],
  );

  setUp(() {
    originalLauncher = UrlLauncherPlatform.instance;
    stubLauncher = _StubUrlLauncherPlatform();
    UrlLauncherPlatform.instance = stubLauncher;
    sentryService = _RecordingSentryService();
  });

  tearDown(() {
    UrlLauncherPlatform.instance = originalLauncher;
  });

  group('launchExternalPaymentLink', () {
    test('returns false without launching when unsupported', () async {
      final handled = await launchExternalPaymentLink(
        isSupported: false,
        product: productWithLink,
        sentryService: sentryService,
        isMounted: () => true,
      );

      expect(handled, isFalse);
      expect(stubLauncher.launchedUrls, isEmpty);
      expect(sentryService.capturedExceptions, isEmpty);
    });

    test('returns false without launching when paymentLink is null', () async {
      final handled = await launchExternalPaymentLink(
        isSupported: true,
        product: productWithoutLink,
        sentryService: sentryService,
        isMounted: () => true,
      );

      expect(handled, isFalse);
      expect(stubLauncher.launchedUrls, isEmpty);
    });

    test('launches externalPaymentUri and returns true on success', () async {
      final handled = await launchExternalPaymentLink(
        isSupported: true,
        product: productWithLink,
        sentryService: sentryService,
        isMounted: () => true,
      );

      expect(handled, isTrue);
      expect(stubLauncher.launchedUrls, ['https://wa.me/918982068851?text=Hi']);
      expect(sentryService.capturedExceptions, isEmpty);
    });

    test('returns false when launchUrl returns false while mounted', () async {
      stubLauncher.result = false;

      final handled = await launchExternalPaymentLink(
        isSupported: true,
        product: productWithLink,
        sentryService: sentryService,
        isMounted: () => true,
      );

      expect(handled, isFalse);
      expect(sentryService.capturedExceptions, isEmpty);
    });

    test('returns true when launchUrl returns false after unmount', () async {
      var mounted = true;
      stubLauncher.pendingLaunch = Completer<bool>();

      final future = launchExternalPaymentLink(
        isSupported: true,
        product: productWithLink,
        sentryService: sentryService,
        isMounted: () => mounted,
      );

      mounted = false;
      stubLauncher.pendingLaunch!.complete(false);

      expect(await future, isTrue);
    });

    test(
      'captures exception to Sentry and returns false when mounted',
      () async {
        stubLauncher.error = StateError('launch failed');

        final handled = await launchExternalPaymentLink(
          isSupported: true,
          product: productWithLink,
          sentryService: sentryService,
          isMounted: () => true,
        );

        expect(handled, isFalse);
        expect(sentryService.capturedExceptions, hasLength(1));
      },
    );

    test(
      'captures exception to Sentry and returns true when unmounted mid-flight',
      () async {
        var mounted = true;
        stubLauncher.pendingLaunch = Completer<bool>();

        final future = launchExternalPaymentLink(
          isSupported: true,
          product: productWithLink,
          sentryService: sentryService,
          isMounted: () => mounted,
        );

        mounted = false;
        stubLauncher.pendingLaunch!.completeError(StateError('launch crashed'));

        expect(await future, isTrue);
        expect(sentryService.capturedExceptions, hasLength(1));
      },
    );
  });
}
