import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_auth/smart_auth.dart';

/// Parsed phone number returned from a device phone number hint prompt.
@immutable
class PhoneNumberHintResult {
  const PhoneNumberHintResult({this.countryCode, required this.nationalNumber});

  /// Calling code including leading `+` (e.g. `+91`), or `null` when unknown.
  final String? countryCode;

  /// National subscriber number digits without calling code.
  final String nationalNumber;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhoneNumberHintResult &&
          runtimeType == other.runtimeType &&
          countryCode == other.countryCode &&
          nationalNumber == other.nationalNumber;

  @override
  int get hashCode => Object.hash(countryCode, nationalNumber);
}

/// Service that wraps Android's Phone Number Hint API via `smart_auth`.
class PhoneNumberHintService {
  PhoneNumberHintService({
    Future<String?> Function()? requestHintOverride,
    bool Function()? isAndroidOverride,
  }) : _requestHintOverride = requestHintOverride,
       _isAndroidOverride = isAndroidOverride;

  final Future<String?> Function()? _requestHintOverride;
  final bool Function()? _isAndroidOverride;

  // Ordered longest-first at lookup time so 3-digit codes match before 2/1-digit prefixes.
  static const List<String> _knownCallingCodes = [
    '971',
    '973',
    '974',
    '977',
    '965',
    '966',
    '968',
    '880',
    '234',
    '254',
    '91',
    '92',
    '94',
    '86',
    '82',
    '81',
    '65',
    '64',
    '61',
    '60',
    '55',
    '52',
    '49',
    '44',
    '39',
    '34',
    '33',
    '27',
    '7',
    '1',
  ];

  bool get _isAndroid =>
      _isAndroidOverride?.call() ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  /// Requests the device phone number hint on Android.
  ///
  /// Returns `null` on non-Android platforms, when dismissed, or on error.
  Future<PhoneNumberHintResult?> requestPhoneNumberHint() async {
    if (!_isAndroid) return null;

    try {
      if (_requestHintOverride != null) {
        final raw = await _requestHintOverride();
        if (raw == null || raw.trim().isEmpty) return null;
        return parsePhoneNumberHint(raw);
      }

      final result = await SmartAuth.instance.requestPhoneNumberHint();
      final raw = result.data;
      if (kDebugMode) {
        final prefix = raw == null
            ? 'null'
            : raw.substring(0, raw.length.clamp(0, 4));
        debugPrint(
          'PhoneNumberHintService: state=${result.state}, '
          'hasData=${result.hasData}, prefix=$prefix, len=${raw?.length}, '
          'error=${result.error}',
        );
      }
      if (raw == null || raw.trim().isEmpty) return null;
      return parsePhoneNumberHint(raw);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('PhoneNumberHintService: exception=$e');
      }
      return null;
    }
  }

  /// Parses a raw phone number hint string into country code and national number.
  static PhoneNumberHintResult? parsePhoneNumberHint(
    String raw, {
    String? fallbackCountryCode,
  }) {
    final normalized = raw.replaceAll(RegExp(r'[^\d+]'), '');
    if (normalized.isEmpty) return null;

    if (normalized.startsWith('+')) {
      final digits = normalized.substring(1);
      if (digits.isEmpty) return null;

      for (final code in _knownCallingCodes) {
        if (digits.startsWith(code) && digits.length - code.length >= 6) {
          final remainder = digits.substring(code.length);
          // Guard against Play Services prepending a locale prefix (e.g. +44)
          // onto a number that already includes its calling code (e.g. 91XXXXXXXXXX).
          if (remainder.length >= 12) {
            final unwrapped = _unwrapEmbeddedCallingCode(remainder);
            if (unwrapped != null) {
              return unwrapped;
            }
          }
          return PhoneNumberHintResult(
            countryCode: '+$code',
            nationalNumber: remainder,
          );
        }
      }

      return PhoneNumberHintResult(
        countryCode: fallbackCountryCode,
        nationalNumber: digits,
      );
    }

    final digits = normalized.replaceAll('+', '');
    if (digits.isEmpty) return null;
    return PhoneNumberHintResult(
      countryCode: fallbackCountryCode,
      nationalNumber: digits,
    );
  }

  static PhoneNumberHintResult? _unwrapEmbeddedCallingCode(String remainder) {
    for (final innerCode in _knownCallingCodes) {
      if (remainder.startsWith(innerCode)) {
        final national = remainder.substring(innerCode.length);
        if (national.length >= 9 && national.length <= 10) {
          return PhoneNumberHintResult(
            countryCode: '+$innerCode',
            nationalNumber: national,
          );
        }
      }
    }
    return null;
  }
}

/// Riverpod provider for [PhoneNumberHintService].
final phoneNumberHintServiceProvider = Provider<PhoneNumberHintService>(
  (ref) => PhoneNumberHintService(),
);
