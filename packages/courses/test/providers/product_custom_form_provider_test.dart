import 'dart:typed_data';
import 'dart:ui';

import 'package:core/core.dart';
import 'package:courses/providers/product_custom_form_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  ProductCustomFormDto buildForm(List<Map<String, dynamic>> questions) {
    return ProductCustomFormDto.tryFromJson({
      'id': 1,
      'name': 'Product Form',
      'type': 'product',
      'status': 'published',
      'questions': questions,
    })!;
  }

  group('ProductCustomFormState', () {
    test('buildPayload keys by slug, keeps booleans/lists, excludes files', () {
      final form = buildForm([
        {'id': 1, 'slug': 'agree', 'type': 15, 'required': true},
        {
          'id': 2,
          'slug': 'topics',
          'type': 8,
          'choices': ['Math', 'Physics']
        },
        {'id': 3, 'slug': 'photo', 'type': 2, 'required': true},
        {'id': 4, 'slug': 'note', 'type': 5},
      ]);

      final state = ProductCustomFormState(
        answers: const {
          'agree': true,
          'topics': ['Math'],
          'note': 'Hello',
        },
        files: {
          'photo': (name: 'me.png', bytes: Uint8List.fromList([1, 2, 3])),
        },
      );

      final payload = state.buildPayload(form);
      expect(payload, {
        'agree': true,
        'topics': ['Math'],
        'note': 'Hello',
      });
      expect(payload.containsKey('photo'), isFalse);
      expect(state.hasFiles, isTrue);
      expect(state.isConsentDone(form), isTrue);
    });

    test('validates required, regex, numeric, email, url, and file rules', () {
      final form = buildForm([
        {
          'id': 1,
          'slug': 'code',
          'type': 5,
          'required': true,
          'pattern': r'^[A-Z]{3}$',
          'error': 'Enter 3 uppercase letters.',
        },
        {'id': 2, 'slug': 'age', 'type': 3, 'required': true},
        {'id': 3, 'slug': 'score', 'type': 4},
        {'id': 4, 'slug': 'mail', 'type': 13},
        {'id': 5, 'slug': 'site', 'type': 14},
        {'id': 6, 'slug': 'doc', 'type': 1, 'required': true},
        {'id': 7, 'slug': 'agree', 'type': 15, 'required': true},
      ]);

      final invalidState = ProductCustomFormState(
        answers: const {
          'code': 'ab1',
          'age': 'twenty',
          'score': 'not-a-number',
          'mail': 'bad-email',
          'site': 'ftp://example.com',
          'agree': false,
        },
        files: {
          'doc': (name: 'virus.exe', bytes: Uint8List.fromList([1])),
        },
      );

      final errors = invalidState.validateLocally(form, l10n);
      expect(errors['code'], 'Enter 3 uppercase letters.');
      expect(errors['age'], l10n.storeCustomFormInvalidNumber);
      expect(errors['score'], l10n.storeCustomFormInvalidDecimal);
      expect(errors['mail'], l10n.storeCustomFormInvalidEmail);
      expect(errors['site'], l10n.storeCustomFormInvalidWebsite);
      expect(errors['doc'], isNotNull);
      expect(errors['agree'], l10n.storeCustomFormRequiredError);
    });
  });

  group('parseCustomFormValidationErrors', () {
    final req = RequestOptions(path: '/api/v3/orders/');

    test('parses wrapped {"custom_fields": {...}} shape', () {
      final err = DioException(
        requestOptions: req,
        response: Response(
          requestOptions: req,
          statusCode: 400,
          data: {
            'custom_fields': {
              'full-name': ['This field is required.'],
              '__all__': ['Form invalid.'],
            },
          },
        ),
      );
      final parsed = parseCustomFormValidationErrors(err);
      expect(parsed.isCustomFormError, isTrue);
      expect(parsed.fieldErrors['full-name'], 'This field is required.');
      expect(parsed.generalError, 'Form invalid.');
    });

    test('parses flat slug errors and detail error shape', () {
      final flatErr = DioException(
        requestOptions: req,
        response: Response(
          requestOptions: req,
          statusCode: 400,
          data: {
            'full-name': ['Already taken.'],
          },
        ),
      );
      final parsedFlat = parseCustomFormValidationErrors(
        flatErr,
        knownSlugs: {'full-name'},
      );
      expect(parsedFlat.isCustomFormError, isTrue);
      expect(parsedFlat.fieldErrors['full-name'], 'Already taken.');

      final detailErr = DioException(
        requestOptions: req,
        response: Response(
          requestOptions: req,
          statusCode: 400,
          data: {'detail': 'Response already submitted for this order.'},
        ),
      );
      final parsedDetail = parseCustomFormValidationErrors(detailErr);
      expect(
        parsedDetail.generalError,
        'Response already submitted for this order.',
      );
    });
  });
}
