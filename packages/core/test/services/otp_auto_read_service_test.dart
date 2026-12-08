import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OtpAutoReadService.extractOtpCode', () {
    test('extracts 4-digit OTP code from SMS message', () {
      expect(
        OtpAutoReadService.extractOtpCode('Your verification code is 4321.'),
        '4321',
      );
      expect(OtpAutoReadService.extractOtpCode('1234'), '1234');
    });

    test('does not match partial substring of longer numbers', () {
      expect(
        OtpAutoReadService.extractOtpCode('Order 123456 confirmed'),
        isNull,
      );
    });

    test('returns null for null, empty, or non-matching text', () {
      expect(OtpAutoReadService.extractOtpCode(null), isNull);
      expect(OtpAutoReadService.extractOtpCode('   '), isNull);
      expect(OtpAutoReadService.extractOtpCode('No code here'), isNull);
    });
  });

  group('OtpAutoReadService.listenForOtp', () {
    test('returns extracted OTP on Android when listener succeeds', () async {
      final service = OtpAutoReadService(
        isAndroidOverride: () => true,
        listenForOtpOverride: () async => 'OTP: 9876',
      );

      final code = await service.listenForOtp(length: 4);

      expect(code, '9876');
    });

    test('returns null on non-Android platforms without listening', () async {
      var called = false;
      final service = OtpAutoReadService(
        isAndroidOverride: () => false,
        listenForOtpOverride: () async {
          called = true;
          return '1234';
        },
      );

      final code = await service.listenForOtp(length: 4);

      expect(code, isNull);
      expect(called, isFalse);
    });

    test(
      'returns null silently when listener throws or is dismissed',
      () async {
        final throwingService = OtpAutoReadService(
          isAndroidOverride: () => true,
          listenForOtpOverride: () async => throw Exception('Consent denied'),
        );
        final dismissedService = OtpAutoReadService(
          isAndroidOverride: () => true,
          listenForOtpOverride: () async => null,
        );

        expect(await throwingService.listenForOtp(), isNull);
        expect(await dismissedService.listenForOtp(), isNull);
      },
    );
  });

  group('OtpAutoReadService.disposeListener', () {
    test(
      'invokes dispose override on Android and skips on non-Android',
      () async {
        var disposedCount = 0;
        final androidService = OtpAutoReadService(
          isAndroidOverride: () => true,
          disposeListenerOverride: () async {
            disposedCount++;
          },
        );
        final iosService = OtpAutoReadService(
          isAndroidOverride: () => false,
          disposeListenerOverride: () async {
            disposedCount++;
          },
        );

        await iosService.disposeListener();
        expect(disposedCount, 0);

        await androidService.disposeListener();
        expect(disposedCount, 1);
      },
    );
  });
}
