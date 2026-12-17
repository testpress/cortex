import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('externalPaymentLinkSupportedProvider', () {
    test('returns true on Android and false on iOS', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        final androidContainer = ProviderContainer();
        addTearDown(androidContainer.dispose);
        expect(
          androidContainer.read(externalPaymentLinkSupportedProvider),
          isTrue,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        final iosContainer = ProviderContainer();
        addTearDown(iosContainer.dispose);
        expect(
          iosContainer.read(externalPaymentLinkSupportedProvider),
          isFalse,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });
}
