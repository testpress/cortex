import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/screens/otp_screen.dart';

class _FakeAuth extends Auth {
  final List<OtpDeliveryChannel?> resendChannels = [];

  @override
  FutureOr<bool> build() => false;

  @override
  Future<void> generateOtp({
    required String phoneNumber,
    required String countryCode,
    String? email,
    OtpDeliveryChannel? channel,
  }) async {
    resendChannels.add(channel);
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
    InstituteSettings? settings,
    OtpDeliveryChannel initialChannel = OtpDeliveryChannel.sms,
    _FakeAuth? auth,
  }) {
    final router = GoRouter(
      initialLocation: '/otp',
      routes: [
        GoRoute(
          path: '/otp',
          builder: (context, state) => OtpScreen(
            phoneNumber: '5551234567',
            countryCode: '+1',
            initialChannel: initialChannel,
          ),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const SizedBox.shrink(),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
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

  Future<void> expireResendCountdown(WidgetTester tester) async {
    for (var second = 0; second < 30; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  testWidgets(
    'shows inline SMS-only resend when both WhatsApp OTP flags are false',
    (tester) async {
      final auth = _FakeAuth();

      await tester.pumpWidget(
        createTestApp(
          auth: auth,
          settings: buildSettings(
            isWhatsappOtpEnabled: false,
            isInitialWhatsappOtpEnabled: false,
          ),
        ),
      );
      await expireResendCountdown(tester);

      expect(find.text('Resend'), findsOneWidget);
      expect(find.text('Resend via SMS'), findsNothing);
      expect(find.text('Resend via WhatsApp'), findsNothing);

      await tester.tap(find.text('Resend'));
      await tester.pump();

      expect(auth.resendChannels, [OtpDeliveryChannel.sms]);
      expect(find.text('Code sent again by SMS.'), findsOneWidget);
    },
  );

  testWidgets(
    'shows SMS and WhatsApp resend options when resend-only flag is true',
    (tester) async {
      await tester.pumpWidget(
        createTestApp(
          settings: buildSettings(
            isWhatsappOtpEnabled: true,
            isInitialWhatsappOtpEnabled: false,
          ),
        ),
      );
      await expireResendCountdown(tester);

      expect(find.text('Resend via SMS'), findsOneWidget);
      expect(find.text('Resend via WhatsApp'), findsOneWidget);
      expect(find.text('Resend'), findsNothing);
    },
  );

  testWidgets(
    'shows WhatsApp verification subtitle and channel resend when both flags are true',
    (tester) async {
      final auth = _FakeAuth();

      await tester.pumpWidget(
        createTestApp(
          auth: auth,
          initialChannel: OtpDeliveryChannel.whatsapp,
          settings: buildSettings(
            isWhatsappOtpEnabled: true,
            isInitialWhatsappOtpEnabled: true,
          ),
        ),
      );

      expect(
        find.text('Enter the 4 digit code sent to your 55*****567 on WhatsApp'),
        findsOneWidget,
      );

      await expireResendCountdown(tester);
      expect(find.text('Resend via SMS'), findsOneWidget);
      expect(find.text('Resend via WhatsApp'), findsOneWidget);

      await tester.tap(find.text('Resend via SMS'));
      await tester.pump();

      expect(auth.resendChannels, [OtpDeliveryChannel.sms]);
      expect(find.text('Code sent again by SMS.'), findsOneWidget);
      expect(
        find.text('Enter the 4 digit code sent to your 55*****567'),
        findsOneWidget,
      );
    },
  );
}
