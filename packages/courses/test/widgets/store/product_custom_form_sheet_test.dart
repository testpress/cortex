import 'dart:typed_data';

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

  testWidgets(
      'ProductCustomFormSheet preserves answers across 400 retry on discount/installment submit',
      (tester) async {
    final form = ProductCustomFormDto.tryFromJson({
      'id': 3,
      'name': 'Retry Form',
      'status': 'published',
      'questions': [
        {
          'id': 1,
          'slug': 'student-id',
          'type': 5,
          'label': 'Student ID',
          'required': true,
        },
        {
          'id': 2,
          'slug': 'consent',
          'type': 15,
          'label': 'I agree',
          'required': true,
        },
      ],
    })!;

    var attempts = 0;
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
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
                child: ProductCustomFormSheet(
                  productSlug: 'retry-course',
                  form: form,
                  onSubmit: () async {
                    attempts++;
                    final notifier = container.read(
                      productCustomFormControllerProvider('retry-course')
                          .notifier,
                    );
                    if (attempts == 1) {
                      const apiError = ApiException(
                        'Invalid custom fields',
                        type: ApiErrorType.badRequest,
                        statusCode: 400,
                        data: {
                          'custom_fields': {
                            'student-id': ['Student ID already registered.'],
                          },
                        },
                      );
                      notifier.applyServerErrors(
                        parseCustomFormValidationErrors(
                          apiError,
                          knownSlugs: {'student-id', 'consent'},
                        ),
                        fallbackMessage: 'Please check your answers.',
                      );
                      return;
                    }
                    notifier.markOrderSubmitted(999);
                  },
                  onClose: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(CustomFormToggle));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'ID-100');
    await tester.pump();
    await tester.tap(find.text('Continue to payment'));
    await tester.pump();

    // First attempt returned 400 -> inline server error shown, value preserved.
    expect(attempts, 1);
    expect(find.text('Student ID already registered.'), findsOneWidget);
    expect(
      container
          .read(productCustomFormControllerProvider('retry-course'))
          .answers['student-id'],
      'ID-100',
    );

    // Retry with corrected value -> clears error and marks order submitted.
    await tester.enterText(find.byType(EditableText), 'ID-200');
    await tester.pump();
    await tester.tap(find.text('Continue to payment'));
    await tester.pump();

    expect(attempts, 2);
    expect(
      container
          .read(productCustomFormControllerProvider('retry-course'))
          .submittedOrderId,
      999,
    );
  });

  testWidgets(
      'ProductCustomFormFieldInput file remove (x) button meets 48dp target and semantics',
      (tester) async {
    final handle = tester.ensureSemantics();
    final form = ProductCustomFormDto.tryFromJson({
      'id': 4,
      'name': 'File Form',
      'status': 'published',
      'questions': [
        {
          'id': 1,
          'slug': 'id-proof',
          'type': 1,
          'label': 'ID Proof',
          'required': true,
        },
      ],
    })!;

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(
      productCustomFormControllerProvider('file-course'),
      (_, __) {},
    );
    container
        .read(productCustomFormControllerProvider('file-course').notifier)
        .setFile(
            'id-proof', (name: 'card.pdf', bytes: Uint8List.fromList([1])));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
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
                child: ProductCustomFormSheet(
                  productSlug: 'file-course',
                  form: form,
                  onSubmit: () async {},
                  onClose: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final removeFinder = find.bySemanticsLabel('Remove');
    expect(removeFinder, findsOneWidget);
    final size = tester.getSize(removeFinder);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));

    await tester.tap(removeFinder);
    await tester.pump();
    expect(
      container
          .read(productCustomFormControllerProvider('file-course'))
          .files['id-proof'],
      isNull,
    );
    handle.dispose();
  });
}
