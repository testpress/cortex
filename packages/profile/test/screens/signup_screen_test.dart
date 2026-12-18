import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/screens/signup_screen.dart';
import 'package:skeletonizer/skeletonizer.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _Browser extends UrlLauncherPlatform {
  String? openedUrl;
  PreferredLaunchMode? launchMode;

  @override
  Null get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    openedUrl = url;
    launchMode = options.mode;
    return true;
  }
}

class _SignupAuth extends Auth {
  Map<String, Object>? answers;
  String? submittedCountry;
  int submissions = 0;
  bool reject = true;
  bool? signedInAfterRegistration;
  ({String username, String code})? verification;

  @override
  Future<bool> build() async => false;

  @override
  Future<void> register({
    required String username,
    required String email,
    required String password,
    String? phone,
    String? countryCode,
    String? firstName,
    Map<String, Object> customFields = const {},
    Map<String, RegistrationUpload> uploads = const {},
    bool signInAfterRegistration = true,
  }) async {
    submissions++;
    signedInAfterRegistration = signInAfterRegistration;
    answers = customFields;
    submittedCountry = countryCode;
    if (reject) {
      throw const ApiException(
        'Invalid fields',
        type: ApiErrorType.badRequest,
        data: {
          'custom_fields': {
            '682': ['Enter a valid date.'],
          },
        },
      );
    }
  }

  @override
  Future<void> verifyRegistration({
    required String username,
    required String code,
  }) async {
    verification = (username: username, code: code);
  }
}

void main() {
  testWidgets('skeletonizes the original signup form until fields load', (
    tester,
  ) async {
    final pending = Completer<List<RegistrationField>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          registrationFormProvider.overrideWith((_) => pending.future),
        ],
        child: DesignProvider(
          config: DesignConfig.defaults(),
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SignupScreen(),
          ),
        ),
      ),
    );
    await tester.pump();

    final skeleton = find.byWidgetPredicate((widget) => widget is Skeletonizer);
    expect(skeleton, findsOneWidget);
    expect(
      find.descendant(of: skeleton, matching: find.byType(AppTextField)),
      findsNWidgets(4),
    );
    expect(
      find.descendant(of: skeleton, matching: find.byType(Bone)),
      findsNothing,
    );
    final register = find.widgetWithText(AppButton, 'Register');
    expect(tester.widget<AppButton>(register).onPressed, isNull);

    pending.complete(const [
      RegistrationField(
        id: 'username',
        label: 'Username',
        type: RegistrationFieldType.text,
        required: true,
        order: 0,
        options: [],
      ),
    ]);
    await tester.pumpAndSettle();

    expect(skeleton, findsNothing);
    expect(find.byType(AppTextField), findsOneWidget);
    expect(tester.widget<AppButton>(register).onPressed, isNotNull);
  });

  testWidgets('opens the terms link, requires consent and shows field errors', (
    tester,
  ) async {
    final browser = _Browser();
    final original = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = browser;
    addTearDown(() => UrlLauncherPlatform.instance = original);
    final auth = _SignupAuth();
    final fields = [
      for (final (id, label, type) in [
        ('username', 'Username', 'text'),
        ('email', 'Email', 'email'),
        ('password', 'Password', 'password'),
        ('phone', 'Phone', 'phone'),
        ('country_code', 'Country code', 'select'),
        ('683', 'Course', 9),
        ('682', 'Date of birth', 11),
        (
          '677',
          '<p>Agree to the <a href="https://example.test/terms">'
              'Terms &amp; Conditions</a>.</p>',
          15,
        ),
      ])
        RegistrationField.fromJson({
          'id': id,
          'label': label,
          'type': type,
          'required': id != '683',
          'order': 0,
          'options': [
            if (id == 'country_code') {'value': 'IN', 'label': 'India'},
            if (id == '683') ...[
              {'value': 'foundation', 'label': 'Foundation'},
              for (var i = 1; i <= 8; i++)
                {'value': 'option-$i', 'label': 'Course $i'},
            ],
          ],
        }),
    ];
    final router = GoRouter(
      initialLocation: '/signup',
      routes: [
        GoRoute(path: '/signup', builder: (_, _) => const SignupScreen()),
        GoRoute(path: '/home', builder: (_, _) => const Text('Welcome')),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          registrationFormProvider.overrideWith((_) async => fields),
          authProvider.overrideWith(() => auth),
        ],
        child: DesignProvider(
          config: DesignConfig.defaults(),
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final inputs = find.byType(TextField);
    expect(find.byKey(const ValueKey('signup-country-code')), findsOneWidget);
    final phone = find.text('Phone number');
    final password = find.text('Set Password');
    final course = find.text('Course');
    expect(
      tester.getTopLeft(phone).dy,
      lessThan(tester.getTopLeft(password).dy),
    );
    expect(
      tester.getTopLeft(password).dy,
      lessThan(tester.getTopLeft(course).dy),
    );
    for (final (i, value) in [
      'student',
      'student@example.test',
      '9876543210',
      'password123',
      '2010-10-10',
    ].indexed) {
      await tester.ensureVisible(inputs.at(i));
      await tester.enterText(inputs.at(i), value);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    final dropdown = find.byKey(const ValueKey('signup-options-683'));
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/signup');
    final search = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText == 'Search options',
    );
    await tester.ensureVisible(search);
    await tester.enterText(search, 'unmatched');
    await tester.pumpAndSettle();
    expect(find.text('No options found.'), findsOneWidget);
    await tester.enterText(search, 'found');
    await tester.pumpAndSettle();
    expect(find.text('Course 1'), findsNothing);
    final option = find.text('Foundation');
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(search, findsNothing);

    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    final check = find.byIcon(LucideIcons.check);
    expect(check, findsOneWidget);
    expect(
      tester.widget<Icon>(check).color,
      Design.of(tester.element(check)).colors.textPrimary,
    );
    expect(find.text('Remove'), findsNothing);

    final clear = find.descendant(
      of: dropdown,
      matching: find.byIcon(LucideIcons.x),
    );
    await tester.ensureVisible(clear);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(find.text('Select an option'), findsOneWidget);
    expect(check, findsNothing);

    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pumpAndSettle();

    final label = find.textContaining('Agree to the', findRichText: true).first;
    await tester.ensureVisible(label);
    await tester.pumpAndSettle();
    final paragraph = tester.renderObject<RenderParagraph>(label);
    final linkStart = paragraph.text.toPlainText().indexOf('Terms');
    final linkBounds = paragraph
        .getBoxesForSelection(
          TextSelection(baseOffset: linkStart, extentOffset: linkStart + 5),
        )
        .first;
    await tester.tapAt(paragraph.localToGlobal(linkBounds.toRect().center));
    await tester.pumpAndSettle();
    expect(browser.openedUrl, 'https://example.test/terms');
    expect(browser.launchMode, PreferredLaunchMode.externalApplication);

    final submit = find.text('Register');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(auth.submissions, 0);
    expect(find.text('*Required'), findsOneWidget);

    final checkbox = find.byIcon(LucideIcons.square);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(auth.answers, {
      '683': 'foundation',
      '682': '2010-10-10',
      '677': true,
    });
    expect(auth.submittedCountry, 'IN');
    expect(find.text('Enter a valid date.'), findsOneWidget);

    auth.reject = false;
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
  });
  testWidgets('verifies SMS signup without submitting registration twice', (
    tester,
  ) async {
    final auth = _SignupAuth()..reject = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          registrationFormProvider.overrideWith(
            (_) async => [
              for (final (id, type) in [
                ('username', RegistrationFieldType.text),
                ('email', RegistrationFieldType.email),
                ('password', RegistrationFieldType.password),
              ])
                RegistrationField(
                  id: id,
                  label: id,
                  type: type,
                  required: true,
                  order: 0,
                  options: const [],
                ),
            ],
          ),
          instituteSettingsProvider.overrideWith(
            (_) => InstituteSettings.fromJson({'verification_method': 'M'}),
          ),
          authProvider.overrideWith(() => auth),
        ],
        child: DesignProvider(
          config: DesignConfig.defaults(),
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SignupScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final inputs = find.byType(TextField);
    await tester.enterText(inputs.at(0), 'student');
    await tester.enterText(inputs.at(1), 'student@example.test');
    await tester.enterText(inputs.at(2), 'password123');
    final register = find.text('Register');
    await tester.ensureVisible(register);
    await tester.tap(register);
    await tester.pumpAndSettle();

    expect(auth.signedInAfterRegistration, isFalse);
    expect(register, findsNothing);
    await tester.enterText(find.byType(TextField), '0123456');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    expect(auth.submissions, 1);
    expect(auth.verification, (username: 'student', code: '0123456'));
    expect(
      find.textContaining('Your phone number is verified'),
      findsOneWidget,
    );
  });
}
