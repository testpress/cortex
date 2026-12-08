import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PhoneNumberHintService.parsePhoneNumberHint', () {
    test('splits +91 E.164 number into country code and national number', () {
      final result = PhoneNumberHintService.parsePhoneNumberHint(
        '+919876543210',
      );

      expect(
        result,
        const PhoneNumberHintResult(
          countryCode: '+91',
          nationalNumber: '9876543210',
        ),
      );
    });

    test('splits 3-digit calling code (+971) before shorter prefixes', () {
      final result = PhoneNumberHintService.parsePhoneNumberHint(
        '+971 50 123 4567',
      );

      expect(
        result,
        const PhoneNumberHintResult(
          countryCode: '+971',
          nationalNumber: '501234567',
        ),
      );
    });

    test('splits 1-digit calling code (+1) correctly', () {
      final result = PhoneNumberHintService.parsePhoneNumberHint(
        '+1 (555) 123-4567',
      );

      expect(
        result,
        const PhoneNumberHintResult(
          countryCode: '+1',
          nationalNumber: '5551234567',
        ),
      );
    });

    test(
      'unwraps locale-prepended +44 when Play Services wraps 91 + 10 digits',
      () {
        final result = PhoneNumberHintService.parsePhoneNumberHint(
          '+44919876543210',
        );

        expect(
          result,
          const PhoneNumberHintResult(
            countryCode: '+91',
            nationalNumber: '9876543210',
          ),
        );
      },
    );

    test('preserves legitimate +44 UK 10-digit mobile numbers', () {
      final result = PhoneNumberHintService.parsePhoneNumberHint(
        '+447911123456',
      );

      expect(
        result,
        const PhoneNumberHintResult(
          countryCode: '+44',
          nationalNumber: '7911123456',
        ),
      );
    });

    test('unwraps embedded 9-digit national number with locale prefix', () {
      final result = PhoneNumberHintService.parsePhoneNumberHint(
        '+44971501234567',
      );

      expect(
        result,
        const PhoneNumberHintResult(
          countryCode: '+971',
          nationalNumber: '501234567',
        ),
      );
    });

    test('preserves fallback country code when leading + is absent', () {
      final result = PhoneNumberHintService.parsePhoneNumberHint(
        '98765-43210',
        fallbackCountryCode: '+91',
      );

      expect(
        result,
        const PhoneNumberHintResult(
          countryCode: '+91',
          nationalNumber: '9876543210',
        ),
      );
    });

    test('returns null for empty or non-digit input', () {
      expect(PhoneNumberHintService.parsePhoneNumberHint(''), isNull);
      expect(PhoneNumberHintService.parsePhoneNumberHint('   '), isNull);
      expect(PhoneNumberHintService.parsePhoneNumberHint('+'), isNull);
    });
  });

  group('PhoneNumberHintService.requestPhoneNumberHint', () {
    test('returns parsed result on Android when hint succeeds', () async {
      final service = PhoneNumberHintService(
        isAndroidOverride: () => true,
        requestHintOverride: () async => '+919876543210',
      );

      final result = await service.requestPhoneNumberHint();

      expect(
        result,
        const PhoneNumberHintResult(
          countryCode: '+91',
          nationalNumber: '9876543210',
        ),
      );
    });

    test(
      'returns null on non-Android platforms without calling hint API',
      () async {
        var called = false;
        final service = PhoneNumberHintService(
          isAndroidOverride: () => false,
          requestHintOverride: () async {
            called = true;
            return '+919876543210';
          },
        );

        final result = await service.requestPhoneNumberHint();

        expect(result, isNull);
        expect(called, isFalse);
      },
    );

    test('returns null silently when hint throws or is dismissed', () async {
      final throwingService = PhoneNumberHintService(
        isAndroidOverride: () => true,
        requestHintOverride: () async => throw Exception('Platform failure'),
      );
      final dismissedService = PhoneNumberHintService(
        isAndroidOverride: () => true,
        requestHintOverride: () async => null,
      );

      expect(await throwingService.requestPhoneNumberHint(), isNull);
      expect(await dismissedService.requestPhoneNumberHint(), isNull);
    });
  });
}
