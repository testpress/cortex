import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/screens/otp_screen.dart';

class _MockAuth extends Auth {
  String? verifiedOtp;
  String? verifiedPhone;
  OtpDeliveryChannel? lastResendChannel;

  @override
  FutureOr<bool> build() => false;

  @override
  Future<void> generateOtp({
    required String phoneNumber,
    required String countryCode,
    String? email,
    OtpDeliveryChannel? channel,
  }) async {
    lastResendChannel = channel;
  }

  @override
  Future<void> verifyOtp({
    required String otp,
    String? phoneNumber,
    String? email,
  }) async {
    verifiedOtp = otp;
    verifiedPhone = phoneNumber;
  }
}

void main() {
  Widget createTestApp({
    bool? showWhatsAppOtpOptionOverride,
    OtpAutoReadService? otpAutoReadService,
    _MockAuth? mockAuth,
  }) {
    final router = GoRouter(
      initialLocation: '/otp',
      routes: [
        GoRoute(
          path: '/otp',
          builder: (context, state) => OtpScreen(
            phoneNumber: '5551234567',
            countryCode: '+1',
            showWhatsAppOtpOptionOverride: showWhatsAppOtpOptionOverride,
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
        if (mockAuth != null) authProvider.overrideWith(() => mockAuth),
        otpAutoReadServiceProvider.overrideWithValue(
          otpAutoReadService ??
              OtpAutoReadService(isAndroidOverride: () => false),
        ),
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

  testWidgets('shows channel-specific resend options when enabled', (
    tester,
  ) async {
    await tester.pumpWidget(createTestApp(showWhatsAppOtpOptionOverride: true));
    await expireResendCountdown(tester);

    expect(find.text('Resend via SMS'), findsOneWidget);
    expect(find.text('Resend via WhatsApp'), findsOneWidget);
  });

  testWidgets(
    'pre-fills OTP input and triggers verification when auto-read returns a code',
    (tester) async {
      final mockAuth = _MockAuth();
      final service = OtpAutoReadService(
        isAndroidOverride: () => true,
        listenForOtpOverride: () async => '4321',
      );

      await tester.pumpWidget(
        createTestApp(otpAutoReadService: service, mockAuth: mockAuth),
      );
      await tester.pump();
      await tester.pump();

      expect(mockAuth.verifiedOtp, '4321');
      expect(mockAuth.verifiedPhone, '5551234567');
    },
  );

  testWidgets('configures oneTimeCode autofillHint on OTP input', (
    tester,
  ) async {
    await tester.pumpWidget(createTestApp());
    await tester.pump();

    final otpField = tester.widget<TextField>(find.byType(TextField));
    expect(otpField.autofillHints, contains(AutofillHints.oneTimeCode));
  });

  testWidgets(
    'does not overwrite manually entered 4-digit OTP when listener resolves late',
    (tester) async {
      final completer = Completer<String?>();
      final service = OtpAutoReadService(
        isAndroidOverride: () => true,
        listenForOtpOverride: () => completer.future,
      );

      await tester.pumpWidget(createTestApp(otpAutoReadService: service));
      await tester.pump();

      await tester.enterText(find.byType(TextField), '9999');
      await tester.pump();

      completer.complete('1234');
      await tester.pump();

      final otpField = tester.widget<TextField>(find.byType(TextField));
      expect(otpField.controller?.text, '9999');
    },
  );

  testWidgets('disposes auto-read listener when screen is unmounted', (
    tester,
  ) async {
    var disposed = false;
    final completer = Completer<String?>();
    final service = OtpAutoReadService(
      isAndroidOverride: () => true,
      listenForOtpOverride: () => completer.future,
      disposeListenerOverride: () async {
        disposed = true;
      },
    );

    await tester.pumpWidget(createTestApp(otpAutoReadService: service));
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(disposed, isTrue);
    completer.complete(null);
  });

  testWidgets(
    're-triggers auto-read listening on SMS resend and ignores stale listener',
    (tester) async {
      var listenCount = 0;
      var disposeCount = 0;
      final firstCompleter = Completer<String?>();
      final mockAuth = _MockAuth();
      final service = OtpAutoReadService(
        isAndroidOverride: () => true,
        listenForOtpOverride: () {
          listenCount++;
          if (listenCount == 1) return firstCompleter.future;
          return Future.value(null);
        },
        disposeListenerOverride: () async {
          disposeCount++;
        },
      );

      await tester.pumpWidget(
        createTestApp(
          showWhatsAppOtpOptionOverride: true,
          otpAutoReadService: service,
          mockAuth: mockAuth,
        ),
      );
      await tester.pump();
      expect(listenCount, 1);

      await expireResendCountdown(tester);
      await tester.tap(find.text('Resend via SMS'));
      await tester.pump();
      await tester.pump();

      expect(mockAuth.lastResendChannel, OtpDeliveryChannel.sms);
      expect(disposeCount, 1);
      expect(listenCount, 2);

      // Stale result from the first listener must be ignored.
      firstCompleter.complete('1111');
      await tester.pump();
      expect(mockAuth.verifiedOtp, isNull);
    },
  );

  testWidgets('does not re-trigger auto-read listening on WhatsApp resend', (
    tester,
  ) async {
    var listenCount = 0;
    final mockAuth = _MockAuth();
    final service = OtpAutoReadService(
      isAndroidOverride: () => true,
      listenForOtpOverride: () async {
        listenCount++;
        return null;
      },
    );

    await tester.pumpWidget(
      createTestApp(
        showWhatsAppOtpOptionOverride: true,
        otpAutoReadService: service,
        mockAuth: mockAuth,
      ),
    );
    await tester.pump();
    expect(listenCount, 1);

    await expireResendCountdown(tester);
    await tester.tap(find.text('Resend via WhatsApp'));
    await tester.pump();
    await tester.pump();

    expect(mockAuth.lastResendChannel, OtpDeliveryChannel.whatsapp);
    expect(listenCount, 1);
  });
}
