import 'dart:async';
import 'dart:convert';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/screens/mobile_login_screen.dart';
import 'package:profile/widgets/login_branding.dart';

class _GenerateOtpCall {
  const _GenerateOtpCall({
    required this.phoneNumber,
    required this.countryCode,
    required this.channel,
  });

  final String phoneNumber;
  final String countryCode;
  final OtpDeliveryChannel? channel;
}

class _FakeAuth extends Auth {
  final List<_GenerateOtpCall> calls = [];

  @override
  FutureOr<bool> build() => false;

  @override
  Future<void> generateOtp({
    required String phoneNumber,
    required String countryCode,
    String? email,
    OtpDeliveryChannel? channel,
  }) async {
    calls.add(
      _GenerateOtpCall(
        phoneNumber: phoneNumber,
        countryCode: countryCode,
        channel: channel,
      ),
    );
  }
}

void main() {
  InstituteSettings buildSettings({
    bool isWhatsappOtpEnabled = false,
    bool isInitialWhatsappOtpEnabled = false,
  }) {
    return InstituteSettings.fromJson({
      'is_whatsapp_otp_enabled': isWhatsappOtpEnabled,
      'is_initial_whatsapp_otp_enabled': isInitialWhatsappOtpEnabled,
    });
  }

  Widget createTestApp({
    PhoneNumberHintService? hintService,
    _FakeAuth? auth,
    InstituteSettings? settings,
    void Function(Object? extra)? onOtpRoute,
  }) {
    final router = GoRouter(
      initialLocation: '/mobile-login',
      routes: [
        GoRoute(
          path: '/mobile-login',
          builder: (context, state) => const MobileLoginScreen(),
        ),
        GoRoute(
          path: '/otp',
          builder: (context, state) {
            onOtpRoute?.call(state.extra);
            return const SizedBox.shrink();
          },
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        if (hintService != null)
          phoneNumberHintServiceProvider.overrideWithValue(hintService),
        if (auth != null) authProvider.overrideWith(() => auth),
        instituteSettingsProvider.overrideWith((ref) => settings),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
  }

  Future<void> enterPhoneNumber(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).last, '9876543210');
    await tester.pump();
  }

  testWidgets('pre-fills country code and phone number when hint succeeds', (
    tester,
  ) async {
    final service = PhoneNumberHintService(
      isAndroidOverride: () => true,
      requestHintOverride: () async => '+15551234567',
    );

    await tester.pumpWidget(createTestApp(hintService: service));
    await tester.pumpAndSettle();

    expect(find.text('+1'), findsOneWidget);
    expect(find.text('5551234567'), findsOneWidget);
  });

  testWidgets(
    'leaves fields editable and shows no error when hint is dismissed',
    (tester) async {
      final service = PhoneNumberHintService(
        isAndroidOverride: () => true,
        requestHintOverride: () async => null,
      );

      await tester.pumpWidget(createTestApp(hintService: service));
      await tester.pumpAndSettle();

      final fields = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      expect(fields.length, 2);
      expect(fields[0].controller?.text, '+91');
      expect(fields[1].controller?.text, isEmpty);
    },
  );

  testWidgets(
    'does not overwrite manually typed phone number when hint resolves late',
    (tester) async {
      final completer = Completer<String?>();
      final service = PhoneNumberHintService(
        isAndroidOverride: () => true,
        requestHintOverride: () => completer.future,
      );

      await tester.pumpWidget(createTestApp(hintService: service));
      await tester.pump();

      final phoneField = find.byType(TextField).last;
      await tester.enterText(phoneField, '9998887776');
      await tester.pump();

      completer.complete('+15551234567');
      await tester.pumpAndSettle();

      expect(find.text('9998887776'), findsOneWidget);
      expect(find.text('5551234567'), findsNothing);
    },
  );

  testWidgets(
    'configures telephoneNumberNational autofillHint on phone field',
    (tester) async {
      final service = PhoneNumberHintService(isAndroidOverride: () => false);

      await tester.pumpWidget(createTestApp(hintService: service));
      await tester.pumpAndSettle();

      final phoneTextField = tester.widget<TextField>(
        find.byType(TextField).last,
      );
      expect(
        phoneTextField.autofillHints,
        contains(AutofillHints.telephoneNumberNational),
      );
    },
  );

  testWidgets(
    'shows single Continue button when both WhatsApp flags are false',
    (tester) async {
      final auth = _FakeAuth();
      Object? otpExtra;

      await tester.pumpWidget(
        createTestApp(
          auth: auth,
          settings: buildSettings(
            isWhatsappOtpEnabled: false,
            isInitialWhatsappOtpEnabled: false,
          ),
          onOtpRoute: (extra) => otpExtra = extra,
        ),
      );

      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Send via SMS'), findsNothing);
      expect(find.text('Send via WhatsApp'), findsNothing);

      await enterPhoneNumber(tester);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(auth.calls, hasLength(1));
      expect(auth.calls.single.phoneNumber, '9876543210');
      expect(auth.calls.single.countryCode, '+91');
      expect(auth.calls.single.channel, isNull);
      expect(otpExtra, {'phoneNumber': '9876543210', 'countryCode': '+91'});
    },
  );

  testWidgets(
    'shows single Continue button when only resend WhatsApp OTP is enabled',
    (tester) async {
      final auth = _FakeAuth();
      Object? otpExtra;

      await tester.pumpWidget(
        createTestApp(
          auth: auth,
          settings: buildSettings(
            isWhatsappOtpEnabled: true,
            isInitialWhatsappOtpEnabled: false,
          ),
          onOtpRoute: (extra) => otpExtra = extra,
        ),
      );

      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Send via SMS'), findsNothing);
      expect(find.text('Send via WhatsApp'), findsNothing);

      await enterPhoneNumber(tester);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(auth.calls, hasLength(1));
      expect(auth.calls.single.channel, isNull);
      expect(otpExtra, {'phoneNumber': '9876543210', 'countryCode': '+91'});
    },
  );

  testWidgets(
    'shows SMS and WhatsApp buttons and sends SMS when initial WhatsApp OTP is enabled',
    (tester) async {
      final auth = _FakeAuth();
      Object? otpExtra;

      await tester.pumpWidget(
        createTestApp(
          auth: auth,
          settings: buildSettings(
            isWhatsappOtpEnabled: true,
            isInitialWhatsappOtpEnabled: true,
          ),
          onOtpRoute: (extra) => otpExtra = extra,
        ),
      );

      expect(find.text('Continue'), findsNothing);
      expect(find.text('Send via SMS'), findsOneWidget);
      expect(find.text('Send via WhatsApp'), findsOneWidget);

      await enterPhoneNumber(tester);
      await tester.tap(find.text('Send via SMS'));
      await tester.pumpAndSettle();

      expect(auth.calls, hasLength(1));
      expect(auth.calls.single.channel, OtpDeliveryChannel.sms);
      expect(otpExtra, {
        'phoneNumber': '9876543210',
        'countryCode': '+91',
        'channel': 'sms',
      });
    },
  );

  testWidgets(
    'sends WhatsApp OTP and forwards channel when Send via WhatsApp is tapped',
    (tester) async {
      final auth = _FakeAuth();
      Object? otpExtra;

      await tester.pumpWidget(
        createTestApp(
          auth: auth,
          settings: buildSettings(
            isWhatsappOtpEnabled: true,
            isInitialWhatsappOtpEnabled: true,
          ),
          onOtpRoute: (extra) => otpExtra = extra,
        ),
      );

      await enterPhoneNumber(tester);
      await tester.tap(find.text('Send via WhatsApp'));
      await tester.pumpAndSettle();

      expect(auth.calls, hasLength(1));
      expect(auth.calls.single.channel, OtpDeliveryChannel.whatsapp);
      expect(otpExtra, {
        'phoneNumber': '9876543210',
        'countryCode': '+91',
        'channel': 'whatsapp',
      });
    },
  );

  testWidgets(
    'renders configured background and hides duplicate branding when asset exists',
    (tester) async {
      const mobileBgPath = 'assets/images/brilliant_pala_login_bg_mobile.jpg';
      AppConfig.loginBackgroundMobilePathOverride = mobileBgPath;
      AppConfig.hideLoginBrandingOnBackgroundOverride = true;
      addTearDown(() {
        AppConfig.loginBackgroundMobilePathOverride = null;
        AppConfig.hideLoginBrandingOnBackgroundOverride = null;
      });
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final bundle = _FakeMobileLoginAssetBundle({mobileBgPath});

      await tester.pumpWidget(
        DefaultAssetBundle(bundle: bundle, child: createTestApp()),
      );
      await tester.pumpAndSettle();

      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, mobileBgPath);
      expect(image.excludeFromSemantics, isTrue);
      expect(find.byType(LoginBranding), findsNothing);
    },
  );
}

final _mobileTestPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _FakeMobileLoginAssetBundle extends CachingAssetBundle {
  _FakeMobileLoginAssetBundle(this.assets);

  final Set<String> assets;

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      final manifest = <String, List<Object>>{
        for (final asset in assets)
          asset: <Object>[
            <String, Object>{'asset': asset},
          ],
      };
      return const StandardMessageCodec().encodeMessage(manifest)!;
    }
    if (key == 'AssetManifest.json') {
      final manifest = <String, List<String>>{
        for (final asset in assets) asset: <String>[asset],
      };
      final bytes = utf8.encode(jsonEncode(manifest));
      return ByteData.sublistView(Uint8List.fromList(bytes));
    }
    if (assets.contains(key)) {
      return ByteData.sublistView(_mobileTestPngBytes);
    }
    throw FlutterError('Unable to load asset: "$key".');
  }
}
