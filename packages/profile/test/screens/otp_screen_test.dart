import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/screens/otp_screen.dart';

class _FakeAuth extends Auth {
  final List<bool> isResendCalls = [];

  @override
  FutureOr<bool> build() => false;

  @override
  Future<void> generateOtp({
    required String phoneNumber,
    required String countryCode,
    String? email,
    bool isResend = false,
  }) async {
    isResendCalls.add(isResend);
  }
}

void main() {
  Widget createTestApp({_FakeAuth? auth}) {
    final router = GoRouter(
      initialLocation: '/otp',
      routes: [
        GoRoute(
          path: '/otp',
          builder: (context, state) =>
              const OtpScreen(phoneNumber: '5551234567', countryCode: '+1'),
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
        otpAutoReadServiceProvider.overrideWithValue(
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

  testWidgets('renders single Resend button and triggers generateOtp on tap', (
    tester,
  ) async {
    final auth = _FakeAuth();

    await tester.pumpWidget(createTestApp(auth: auth));

    expect(
      find.text('Enter the 4 digit code sent to your 55*****567'),
      findsOneWidget,
    );

    await expireResendCountdown(tester);

    expect(find.text('Resend'), findsOneWidget);

    await tester.tap(find.text('Resend'));
    await tester.pump();

    expect(auth.isResendCalls, [true]);
    expect(find.text('Code Resent Successfully!'), findsOneWidget);
  });
}
