import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/screens/mobile_login_screen.dart';

void main() {
  Widget createTestApp({required PhoneNumberHintService hintService}) {
    final router = GoRouter(
      initialLocation: '/mobile-login',
      routes: [
        GoRoute(
          path: '/mobile-login',
          builder: (context, state) => const MobileLoginScreen(),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        phoneNumberHintServiceProvider.overrideWithValue(hintService),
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
}
