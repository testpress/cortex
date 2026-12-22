import 'package:core/data/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QuestionDto', () {
    test('reads explicit skip from the current v3 answer', () {
      final questions = QuestionDto.parseV3List({
        'results': {
          'exam_questions': [
            {'id': 1, 'type': 'R', 'explicitly_skipped': true},
            {'id': 2, 'type': 'C'},
          ],
          'user_answers': [
            {'id': 11, 'exam_question_id': 1, 'selected_answers': []},
            {'id': 12, 'exam_question_id': 2, 'explicitly_skipped': true},
          ],
        },
      });
      final byId = {for (final q in questions) q.id: q};
      expect(byId['11']!.explicitlySkipped, isFalse);
      expect(byId['12']!.explicitlySkipped, isTrue);
      expect(byId['12']!.selectedOptionIds, isEmpty);
    });

    test('review answers retain an explicit skip with no selected options', () {
      final item = ReviewItemDto.fromJson({
        'explicitly_skipped': true,
        'selected_answers': [],
        'question': {'id': 1},
      });
      expect(item.toAnswerDto().explicitlySkipped, isTrue);
      expect(item.toAnswerDto().hasAnswer, isFalse);
    });

    test('offline language variants preserve grading IDs and option order', () {
      final question = QuestionDto.fromJson({
        'id': 'question-id',
        'question_html': 'Question',
        'language': 'en',
        'selected_answers': ['correct'],
        'answers': [
          {'id': 'wrong', 'text_html': 'Wrong'},
          {'id': 'correct', 'text_html': 'Correct', 'is_correct': true},
        ],
        'translations': [
          {
            'language': 'hi',
            'question_html': 'प्रश्न',
            'direction': '<p>निर्देश</p>',
            'answers': [
              {'id': 'correct', 'text_html': 'सही'},
              {'id': 'wrong', 'text_html': 'गलत'},
            ],
          },
        ],
      });

      final downloaded = QuestionDto.fromJson(question.toJson());
      final hindi = downloaded.inLanguage('hi');

      expect(QuestionDto.availableLanguages([downloaded]), {'en', 'hi'});
      expect(downloaded.inLanguage('ta').text, 'Question');
      expect(hindi.id, 'question-id');
      expect(hindi.text, 'प्रश्न');
      expect(hindi.directionHtml, '<p>निर्देश</p>');
      expect(hindi.options.map((option) => option.id), ['wrong', 'correct']);
      expect(hindi.options.map((option) => option.text), ['गलत', 'सही']);
      expect(hindi.selectedOptionIds, ['correct']);
      expect(hindi.correctOptionIds, ['correct']);
    });

    test(
      'derives correct option ids from answer metadata when explicit ids are absent',
      () {
        final question = QuestionDto.fromJson({
          'id': 'q-1',
          'question_html': 'Pick the correct option',
          'type': 'R',
          'answers': [
            {'id': '101', 'text_html': 'Wrong', 'is_correct': false},
            {'id': '102', 'text_html': 'Correct', 'is_correct': true},
          ],
        });

        expect(question.correctOptionIds, ['102']);
        expect(
          question.options.firstWhere((option) => option.id == '102').isCorrect,
          true,
        );
      },
    );

    test('parses verbose string types correctly', () {
      final natQuestion = QuestionDto.fromJson({
        'id': '1',
        'type': 'NAT, Numerical Answer Type',
      });
      expect(natQuestion.type, 'numerical');

      final mcqQuestion = QuestionDto.fromJson({
        'id': '2',
        'type': 'MCQ, Multiple Choice Type',
      });
      expect(mcqQuestion.type, 'singleSelect');

      final msqQuestion = QuestionDto.fromJson({
        'id': '3',
        'type': 'MSQ, Multiple Select Type',
      });
      expect(msqQuestion.type, 'multipleSelect');
    });

    test('parses v3 question type labels regardless of case or padding', () {
      final questions = QuestionDto.parseV3List({
        'results': {
          'user_answers': [
            {'id': 1, 'exam_question_id': 101, 'user_response': 'Essay'},
            {'id': 2, 'exam_question_id': 102},
            {'id': 3, 'exam_question_id': 103},
          ],
          'exam_questions': [
            {'id': 101, 'type': 'Essay', 'order': 1, 'answers': []},
            {'id': 102, 'type': '  SHORT ANSWER  ', 'order': 2},
            {'id': 103, 'type': 'MCQ, Multiple Correct', 'order': 3},
          ],
        },
      });

      expect(questions.map((question) => question.type), [
        'essay',
        'shortAnswer',
        'multipleSelect',
      ]);
    });

    test(
      'preserves normalized question types across toJson/fromJson round-trip',
      () {
        const rawTypes = <String, String>{
          'R': 'singleSelect',
          'C': 'multipleSelect',
          'S': 'shortAnswer',
          'N': 'numerical',
          'E': 'essay',
          'NAT, Numerical Answer Type': 'numerical',
        };

        for (final entry in rawTypes.entries) {
          final original = QuestionDto.fromJson({
            'id': 'q-${entry.key}',
            'type': entry.key,
            'options': [
              {'id': '1', 'text': '42', 'is_correct': true},
            ],
          });
          expect(original.type, entry.value);

          final roundTripped = QuestionDto.fromJson(original.toJson());
          expect(
            roundTripped.type,
            entry.value,
            reason: 'Failed round-trip for raw type ${entry.key}',
          );
        }
      },
    );

    test('preserves already-normalized question types in fromJson', () {
      const normalizedTypes = <String>[
        'singleSelect',
        'multipleSelect',
        'shortAnswer',
        'numerical',
        'essay',
      ];

      for (final type in normalizedTypes) {
        final question = QuestionDto.fromJson({'id': 'q-$type', 'type': type});
        expect(
          question.type,
          type,
          reason: 'Failed direct fromJson for normalized type $type',
        );
      }
    });
  });

  group('AnswerDto', () {
    test(
      'preserves selected option ids for review while serializing numeric ids for the API',
      () {
        final answer = AnswerDto(
          questionId: 'q-1',
          selectedOptions: ['opt-a', '102'],
        );

        expect(answer.selectedOptions, ['opt-a', '102']);
        expect(answer.selectedAnswers, [102]);
        expect(answer.toJson()['selected_answers'], [102]);
      },
    );

    test('allows quiz review submissions to override the review flag', () {
      final answer = AnswerDto(questionId: 'q-1', selectedOptions: ['102']);

      expect(answer.toJson(review: true)['review'], true);
      expect(answer.toJson(review: false)['review'], false);
    });
  });

  group('QuizReviewResultDto', () {
    test('parses standard quiz review format correctly', () {
      final review = QuizReviewResultDto.fromJson({
        'question_id': '659389',
        'selected_answers': ['2426143'],
        'correct_answers': ['2426143'],
        'result': true,
      });

      expect(review.questionId, '659389');
      expect(review.selectedAnswers, ['2426143']);
      expect(review.correctAnswers, ['2426143']);
      expect(review.result, true);
    });

    test(
      'parses attempt question response format with nested fields and correct_option_ids',
      () {
        final review = QuizReviewResultDto.fromJson({
          'id': '1021279043',
          'selected_answers': ['2426143'],
          'correct_option_ids': ['2426143'],
          'question': {'id': '659389', 'question_html': 'Let A be a point...'},
        });

        expect(review.questionId, '659389');
        expect(review.selectedAnswers, ['2426143']);
        expect(review.correctAnswers, ['2426143']);
        expect(
          review.result,
          true,
        ); // derived since result was missing but answers match
      },
    );

    test(
      'parses nested options with is_correct flag to identify correct answers',
      () {
        final review = QuizReviewResultDto.fromJson({
          'id': '1021279043',
          'selected_answers': ['2426143'],
          'question': {
            'id': '659389',
            'options': [
              {'id': '2426143', 'text': 'Option A', 'is_correct': true},
              {'id': '2426144', 'text': 'Option B', 'is_correct': false},
            ],
          },
        });

        expect(review.questionId, '659389');
        expect(review.selectedAnswers, ['2426143']);
        expect(review.correctAnswers, ['2426143']);
        expect(review.result, true);
      },
    );
  });

  group('ReviewItemDto', () {
    test('preserves the uploaded file URL on a file question in review', () {
      const url = 'https://cdn.testpress.example/response.pdf?signature=abc';
      final item = ReviewItemDto.fromJson({
        'id': 9774613,
        'result': 'Pending',
        'files': [
          {'url': url},
        ],
        'question': {'id': 19586, 'type': 'F'},
      });

      expect(item.toQuestionDto().type, 'fileUpload');
      expect(item.toAnswerDto().files, [url]);
      expect(ReviewItemDto.fromJson(item.toJson()).fileUrls, [url]);
    });

    test('fromJson parses short_text, essay_text, and question types', () {
      final item = ReviewItemDto.fromJson({
        'id': '101',
        'order': 2,
        'selected_answers': [],
        'result': 'Correct',
        'short_text': '15',
        'essay_text': 'Detailed explanation',
        'question': {
          'id': 501,
          'question_html': '<p>Calculate value</p>',
          'type': 'N',
          'answers': [
            {'id': 901, 'text_html': '15', 'is_correct': true},
          ],
        },
      });

      expect(item.id, '101');
      expect(item.index, 2);
      expect(item.shortText, '15');
      expect(item.essayText, 'Detailed explanation');
      expect(item.question.type, 'N');
    });

    test(
      'toQuestionDto and toAnswerDto map S, N, E, NAT, and MSQ types and text fields',
      () {
        final cases = <String, String>{
          'S': 'shortAnswer',
          'N': 'numerical',
          'NAT, Numerical Answer Type': 'numerical',
          'E': 'essay',
          'MSQ, Multiple Select Type': 'multipleSelect',
          'Multiple Select': 'multipleSelect',
        };

        for (final entry in cases.entries) {
          final item = ReviewItemDto(
            id: '101',
            index: 1,
            selectedAnswers: const [],
            shortText: '42',
            essayText: 'Essay body',
            question: ReviewQuestionDto(
              id: 501,
              questionHtml: '<p>Question</p>',
              answers: const [],
              type: entry.key,
            ),
          );

          final questionDto = item.toQuestionDto();
          expect(
            questionDto.type,
            entry.value,
            reason: 'raw type: ${entry.key}',
          );
          expect(questionDto.shortText, '42');
          expect(questionDto.essayText, 'Essay body');

          final answerDto = item.toAnswerDto();
          expect(answerDto.shortText, '42');
          expect(answerDto.essayText, 'Essay body');
          expect(answerDto.selectedOptions, isEmpty);
        }
      },
    );

    test('toJson omits null short_text and essay_text consistently', () {
      final withoutText = ReviewItemDto(
        id: '101',
        index: 1,
        selectedAnswers: const [],
        question: const ReviewQuestionDto(
          id: 501,
          questionHtml: '<p>Q</p>',
          answers: [],
          type: 'N',
        ),
      );
      final jsonWithoutText = withoutText.toJson();
      expect(jsonWithoutText.containsKey('short_text'), isFalse);
      expect(jsonWithoutText.containsKey('essay_text'), isFalse);

      final withText = ReviewItemDto(
        id: '101',
        index: 1,
        selectedAnswers: const [],
        shortText: '15',
        essayText: 'Essay',
        question: const ReviewQuestionDto(
          id: 501,
          questionHtml: '<p>Q</p>',
          answers: [],
          type: 'E',
        ),
      );
      final jsonWithText = withText.toJson();
      expect(jsonWithText['short_text'], '15');
      expect(jsonWithText['essay_text'], 'Essay');
    });
  });
}
