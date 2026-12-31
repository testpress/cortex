import 'package:core/core.dart';
import 'package:core/data/auth/types/auth_exception.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrapWithHost(Widget child, {bool disableAnimations = false}) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Builder(
        builder: (context) => DesignProvider(
          config: DesignConfig.light(context: context),
          child: LocalizationProvider(
            child: Builder(
              builder: (context) {
                return WidgetsApp(
                  color: const Color(0xFF000000),
                  locale: LocalizationProvider.of(context).locale,
                  localizationsDelegates: LocalizationProvider.delegates,
                  pageRouteBuilder:
                      <T>(RouteSettings settings, WidgetBuilder builder) =>
                          PageRouteBuilder<T>(
                            settings: settings,
                            pageBuilder: (_, _, _) => builder(context),
                          ),
                  home: child,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'disables Confirm when empty and returns true on valid password',
    (tester) async {
      bool? dialogResult;
      String? verifiedPassword;

      await tester.pumpWidget(
        wrapWithHost(
          Builder(
            builder: (context) => AppButton.primary(
              label: 'Open',
              onPressed: () async {
                dialogResult = await showVerifyPasswordDialog(
                  context,
                  onVerify: (password) async {
                    verifiedPassword = password;
                  },
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text("Verify it's really you"), findsOneWidget);

      // Tapping Confirm while empty does not invoke callback.
      await tester.tap(find.text('Confirm'));
      await tester.pump();
      expect(verifiedPassword, isNull);

      await tester.enterText(find.byType(EditableText), 'pass123');
      await tester.pump();

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(verifiedPassword, 'pass123');
      expect(dialogResult, isTrue);
      expect(find.text("Verify it's really you"), findsNothing);
    },
  );

  testWidgets('cancel closes prompt and returns false', (tester) async {
    bool? dialogResult;

    await tester.pumpWidget(
      wrapWithHost(
        Builder(
          builder: (context) => AppButton.primary(
            label: 'Open',
            onPressed: () async {
              dialogResult = await showVerifyPasswordDialog(
                context,
                onVerify: (_) async {},
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(dialogResult, isFalse);
  });

  testWidgets('wrong password keeps prompt open and shows Incorrect password', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithHost(
        Builder(
          builder: (context) => AppButton.primary(
            label: 'Open',
            onPressed: () => showVerifyPasswordDialog(
              context,
              onVerify: (_) async {
                throw AuthException.invalidCredentials(
                  message: 'Incorrect password',
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), 'wrong');
    await tester.pump();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect password'), findsOneWidget);
    expect(find.text("Verify it's really you"), findsOneWidget);
  });

  testWidgets('rate limit starts countdown and unlocks after cooldown', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithHost(
        Builder(
          builder: (context) => AppButton.primary(
            label: 'Open',
            onPressed: () => showVerifyPasswordDialog(
              context,
              onVerify: (_) async {
                throw const VerifyPasswordRateLimitedException(2);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), 'wrong');
    await tester.pump();
    await tester.tap(find.text('Confirm'));
    await tester.pump();

    expect(find.text('Try again in 2s'), findsOneWidget);
    expect(
      find.text('Too many attempts. Try again in 2 seconds.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Try again in 1s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Confirm'), findsOneWidget);
  });

  testWidgets('unexpected error shows generic message and keeps prompt open', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithHost(
        Builder(
          builder: (context) => AppButton.primary(
            label: 'Open',
            onPressed: () => showVerifyPasswordDialog(
              context,
              onVerify: (_) async => throw StateError('boom'),
            ),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), 'pass123');
    await tester.pump();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(
      find.text('Unable to complete request. Please try again.'),
      findsOneWidget,
    );
    expect(find.text("Verify it's really you"), findsOneWidget);
  });

  testWidgets('omits eye toggle and applies primary focus border and button', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithHost(
        Builder(
          builder: (context) => AppButton.primary(
            label: 'Open',
            onPressed: () =>
                showVerifyPasswordDialog(context, onVerify: (_) async {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byIcon(LucideIcons.eye), findsNothing);
    expect(find.byIcon(LucideIcons.eyeOff), findsNothing);

    final colors = DesignConfig.light().colors;
    final card = tester.widget<Container>(
      find.ancestor(
        of: find.byType(ClipRRect),
        matching: find.byType(Container),
      ),
    );
    final decoration = card.decoration! as BoxDecoration;
    expect(decoration.color, colors.card);

    final field = tester.widget<AppTextField>(find.byType(AppTextField));
    expect(field.obscureText, isTrue);
    expect(field.borderColor, colors.primary);

    await tester.enterText(find.byType(EditableText), 'pass123');
    await tester.pump();

    final confirmButton = tester.widget<AppButton>(
      find.byWidgetPredicate(
        (widget) => widget is AppButton && widget.label == 'Confirm',
      ),
    );
    expect(confirmButton.variant, AppButtonVariant.primary);
    expect(confirmButton.backgroundColor, isNull);

    final cancelSize = tester.getSize(
      find.ancestor(of: find.text('Cancel'), matching: find.byType(AppButton)),
    );
    final confirmSize = tester.getSize(
      find.ancestor(of: find.text('Confirm'), matching: find.byType(AppButton)),
    );
    expect(cancelSize.width, greaterThanOrEqualTo(48));
    expect(cancelSize.height, greaterThanOrEqualTo(48));
    expect(confirmSize.width, greaterThanOrEqualTo(48));
    expect(confirmSize.height, greaterThanOrEqualTo(48));

    final dialogSemantics = tester.widget<Semantics>(
      find
          .ancestor(
            of: find.byWidgetPredicate(
              (widget) =>
                  widget is Container && widget.constraints?.maxWidth == 440,
            ),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(dialogSemantics.properties.namesRoute, isTrue);
    expect(dialogSemantics.properties.label, "Verify it's really you");
  });

  testWidgets('400 error shows server message instead of Incorrect password', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithHost(
        Builder(
          builder: (context) => AppButton.primary(
            label: 'Open',
            onPressed: () => showVerifyPasswordDialog(
              context,
              onVerify: (_) async {
                throw AuthException.validation(
                  message: 'Bad request',
                  statusCode: 400,
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), 'pass123');
    await tester.pump();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('Bad request'), findsOneWidget);
    expect(find.text('Incorrect password'), findsNothing);
  });

  testWidgets('toggles password visibility when showPasswordToggle is true', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithHost(
        Builder(
          builder: (context) => AppButton.primary(
            label: 'Open',
            onPressed: () => showVerifyPasswordDialog(
              context,
              showPasswordToggle: true,
              onVerify: (_) async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<AppTextField>(find.byType(AppTextField)).obscureText,
      isTrue,
    );
    expect(find.byIcon(LucideIcons.eye), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.eye));
    await tester.pump();

    expect(
      tester.widget<AppTextField>(find.byType(AppTextField)).obscureText,
      isFalse,
    );
    expect(find.byIcon(LucideIcons.eyeOff), findsOneWidget);
  });

  testWidgets(
    'shows emptyPasswordError and keeps destructive button enabled when empty',
    (tester) async {
      var called = false;
      await tester.pumpWidget(
        wrapWithHost(
          Builder(
            builder: (context) => AppButton.primary(
              label: 'Open',
              onPressed: () => showVerifyPasswordDialog(
                context,
                confirmLabel: 'Delete Account',
                emptyPasswordError: 'Enter your password to delete',
                allowEmptySubmit: true,
                isDestructive: true,
                onVerify: (_) async {
                  called = true;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final deleteButton = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Delete Account'),
      );
      expect(deleteButton.onPressed, isNotNull);
      expect(deleteButton.backgroundColor, DesignConfig.light().colors.error);

      await tester.tap(find.text('Delete Account'));
      await tester.pump();

      expect(called, isFalse);
      expect(find.text('Enter your password to delete'), findsOneWidget);
    },
  );
}
