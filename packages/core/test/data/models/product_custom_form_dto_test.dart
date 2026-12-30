import 'package:core/data/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProductCustomFormDto', () {
    test('returns null for missing, null, malformed, or draft form', () {
      expect(ProductCustomFormDto.tryFromJson(null), isNull);
      expect(ProductCustomFormDto.tryFromJson('invalid'), isNull);
      expect(
        ProductCustomFormDto.tryFromJson({
          'id': 1,
          'name': 'Draft form',
          'status': 'draft',
          'questions': [],
        }),
        isNull,
      );
    });

    test('filters hidden questions and resolves consent vs questions mode', () {
      final consentOnly = ProductCustomFormDto.tryFromJson({
        'id': 10,
        'name': 'Consent',
        'type': 'product',
        'status': 'published',
        'questions': [
          {
            'id': 1,
            'slug': 'agree-terms',
            'type': 15,
            'label': 'I agree',
            'html': '<a href="https://example.com">Terms</a>',
            'required': true,
            'hidden': false,
          },
          {
            'id': 2,
            'slug': 'hidden-q',
            'type': 5,
            'label': 'Hidden',
            'hidden': true,
          },
        ],
      })!;

      expect(consentOnly.visibleQuestions.map((q) => q.slug), ['agree-terms']);
      expect(consentOnly.mode, ProductCustomFormMode.consent);
      expect(consentOnly.hasFileFields, isFalse);
      expect(
        consentOnly.visibleQuestions.first.consentMarkup,
        '<a href="https://example.com">Terms</a>',
      );

      final allHidden = ProductCustomFormDto.tryFromJson({
        'id': 11,
        'name': 'Hidden',
        'status': 'published',
        'questions': [
          {'id': 1, 'slug': 'hidden', 'type': 5, 'hidden': true},
        ],
      })!;
      expect(allHidden.mode, ProductCustomFormMode.none);

      final questions = ProductCustomFormDto.tryFromJson({
        'id': 12,
        'name': 'Enrollment',
        'status': 'published',
        'questions': [
          {'id': 1, 'slug': 'id-proof', 'type': 1, 'required': true},
          {'id': 2, 'slug': 'agree', 'type': 15, 'required': true},
        ],
      })!;
      expect(questions.mode, ProductCustomFormMode.questions);
      expect(questions.hasFileFields, isTrue);
    });

    test('ProductDto round-trips custom_form safely and omits when null', () {
      final withoutForm = ProductDto.fromJson({
        'id': 1,
        'title': 'Course A',
        'slug': 'course-a',
        'price': '100.00',
        'courses': [1],
      });
      expect(withoutForm.customForm, isNull);
      expect(withoutForm.toJson().containsKey('custom_form'), isFalse);

      final withForm = ProductDto.fromJson({
        'id': 2,
        'title': 'Course B',
        'slug': 'course-b',
        'price': '200.00',
        'courses': [2],
        'custom_form': {
          'id': 9,
          'name': 'Details',
          'type': 'product',
          'status': 'published',
          'questions': [
            {
              'id': 20,
              'slug': 'full-name',
              'type': 5,
              'label': 'Full Name',
              'required': true,
              'choices': [],
              'format': 'letters',
              'pattern': '^[A-Za-z ]+\$',
              'error': 'Letters only',
            },
          ],
        },
      });
      expect(withForm.customForm, isNotNull);
      expect(withForm.toJson()['custom_form']['id'], 9);
      expect(withForm.customForm!.visibleQuestions.first.error, 'Letters only');
    });
  });
}
