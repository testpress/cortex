import 'package:core/core.dart';
import 'package:courses/providers/product_custom_form_provider.dart';
import 'package:courses/widgets/store/product_custom_form_consent_section.dart';
import 'package:courses/widgets/store/product_custom_form_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return ProviderScope(
    child: DesignProvider(
      config: DesignConfig.defaults(),
      child: WidgetsApp(
        color: const Color(0xFFFFFFFF),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        onGenerateRoute: (_) => AppRoute(
          page: Directionality(
            textDirection: TextDirection.ltr,
            child: child,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('ProductCustomFormConsentSection toggles decision box answer',
      (tester) async {
    final form = ProductCustomFormDto.tryFromJson({
      'id': 1,
      'name': 'Consent',
      'status': 'published',
      'questions': [
        {
          'id': 1,
          'slug': 'agree-terms',
          'type': 15,
          'label': 'I agree to the Terms',
          'html': 'I agree to the <a href="https://example.com">Terms</a>',
          'required': true,
        },
      ],
    })!;

    String? toggledSlug;
    bool? toggledValue;

    await tester.pumpWidget(
      _wrap(
        ProductCustomFormConsentSection(
          form: form,
          state: const ProductCustomFormState(),
          onToggle: (slug, value) {
            toggledSlug = slug;
            toggledValue = value;
          },
        ),
      ),
    );

    expect(find.byType(CustomFormToggle), findsOneWidget);
    await tester.tap(find.byType(CustomFormToggle));
    await tester.pump();
    expect(toggledSlug, 'agree-terms');
    expect(toggledValue, isTrue);
  });

  testWidgets(
      'ProductCustomFormSheet hides hidden fields and preserves answers on error',
      (tester) async {
    final form = ProductCustomFormDto.tryFromJson({
      'id': 2,
      'name': 'Details',
      'status': 'published',
      'questions': [
        {
          'id': 1,
          'slug': 'student-name',
          'type': 5,
          'label': 'Student Name',
          'required': true,
        },
        {
          'id': 2,
          'slug': 'hidden-field',
          'type': 5,
          'label': 'Hidden Field',
          'hidden': true,
        },
        {
          'id': 3,
          'slug': 'consent',
          'type': 15,
          'label': 'I confirm details are correct',
          'required': true,
        },
      ],
    })!;

    var submitted = false;
    await tester.pumpWidget(
      _wrap(
        ProductCustomFormSheet(
          productSlug: 'test-course',
          form: form,
          onSubmit: () async => submitted = true,
          onClose: () {},
        ),
      ),
    );

    expect(find.text('Student Name *'), findsOneWidget);
    expect(find.text('Hidden Field'), findsNothing);

    // Gate blocks submit until required consent is checked.
    await tester.tap(find.text('Continue to payment'));
    await tester.pump();
    expect(submitted, isFalse);

    // Check consent and submit without name -> inline required error shown.
    await tester.tap(find.byType(CustomFormToggle));
    await tester.pump();
    await tester.tap(find.text('Continue to payment'));
    await tester.pump();
    expect(submitted, isFalse);
    expect(find.text('This field is required.'), findsOneWidget);

    // Fill name and submit -> passes validation.
    await tester.enterText(find.byType(EditableText), 'Aarav');
    await tester.pump();
    await tester.tap(find.text('Continue to payment'));
    await tester.pump();
    expect(submitted, isTrue);
  });
}
