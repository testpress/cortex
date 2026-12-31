import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/widgets/paid_active_account_preferences_section.dart';

InstituteSettings _buildSettings({required bool allowSignup}) {
  return InstituteSettings.fromJson({
    'allow_signup': allowSignup,
    'allow_profile_edit': true,
  });
}

void main() {
  Widget wrap(Widget child, {InstituteSettings? settings}) {
    return ProviderScope(
      overrides: [instituteSettingsProvider.overrideWith((ref) => settings)],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return Localizations(
                locale: locale,
                delegates: const [...AppLocalizations.localizationsDelegates],
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: MediaQuery(data: const MediaQueryData(), child: child),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  group('AccountPreferencesSection', () {
    testWidgets('hides Delete Account when allowSignup is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const AccountPreferencesSection(),
          settings: _buildSettings(allowSignup: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Delete Account'), findsNothing);
      expect(find.text('Logout'), findsOneWidget);
    });

    testWidgets(
      'shows Delete Account when allowSignup is true and handles tap',
      (tester) async {
        var tapped = false;
        await tester.pumpWidget(
          wrap(
            AccountPreferencesSection(onDeleteAccountTap: () => tapped = true),
            settings: _buildSettings(allowSignup: true),
          ),
        );
        await tester.pumpAndSettle();

        final deleteFinder = find.text('Delete Account');
        expect(deleteFinder, findsOneWidget);

        await tester.tap(deleteFinder);
        await tester.pump();
        expect(tapped, isTrue);
      },
    );
  });
}
