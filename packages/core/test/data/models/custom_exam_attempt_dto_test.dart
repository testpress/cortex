import 'package:flutter_test/flutter_test.dart';
import 'package:core/data/data.dart';

void main() {
  group('CustomExamAttemptDto', () {
    test('parses from JSON correctly', () {
      final json = {
        'id': 10,
        'title': 'Test Attempt',
        'state': 'Completed',
        'remaining_time': '10:00',
        'score': '15.00',
        'correct_count': 12,
        'incorrect_count': 3,
        'total_questions': 15,
        'date': '25 Nov',
        'group': 'This week',
        'questionnaires': [
          {
            'no_of_questions': 15,
            'difficulty_level': ['Medium'],
            'question_types': ['MCQ'],
          },
        ],
      };

      final dto = CustomExamAttemptDto.fromJson(json);

      expect(dto.id, 10);
      expect(dto.title, 'Test Attempt');
      expect(dto.isCompleted, isTrue);
      expect(dto.isRunning, isFalse);
      expect(dto.score, '15.00');
      expect(dto.correctCount, 12);
      expect(dto.incorrectCount, 3);
      expect(dto.totalQuestions, 15);
      expect(dto.calculatedTotalQuestions, 15);
      expect(dto.accuracy, '80%');
      expect(dto.questionnaires.length, 1);
      expect(dto.questionnaires.first.noOfQuestions, 15);
      expect(dto.questionnaires.first.difficultyLevel, ['Medium']);
    });

    test(
      'maps difficulty codes (E, M, H, VE, VH) to human-readable labels',
      () {
        final json = {
          'id': 11,
          'title': 'Test Attempt Codes',
          'state': 'Running',
          'questionnaires': [
            {
              'no_of_questions': 20,
              'difficulty_levels': ['VE', 'E', 'M', 'H', 'VH'],
              'question_types': ['MCQ'],
            },
          ],
        };

        final dto = CustomExamAttemptDto.fromJson(json);
        expect(dto.questionnaires.first.difficultyLevel, [
          'Very Easy',
          'Easy',
          'Medium',
          'Hard',
          'Very Hard',
        ]);
      },
    );

    test('accuracy returns dash when no questions attempted', () {
      const dto = CustomExamAttemptDto(
        id: 1,
        title: 'Empty',
        state: 'Running',
        correctCount: 0,
        incorrectCount: 0,
      );

      expect(dto.accuracy, '–');
    });

    test('toJson serializes correctly', () {
      const dto = CustomExamAttemptDto(
        id: 5,
        title: 'Serializing',
        state: 'Running',
        remainingTime: '05:00',
        questionnaires: [
          CustomExamQuestionnaireDto(
            noOfQuestions: 5,
            difficultyLevel: ['Easy'],
            questionTypes: ['MCQ'],
          ),
        ],
      );

      final json = dto.toJson();
      expect(json['id'], 5);
      expect(json['title'], 'Serializing');
      expect(json['state'], 'Running');
      expect(json['remaining_time'], '05:00');
      expect((json['questionnaires'] as List).length, 1);
    });

    test('parses userexam_id from PATCH response payload', () {
      final json = {
        'id': 1,
        'title': 'My Renamed Custom Test',
        'userexam_id': 134,
        'date': '2026-12-10T15:27:38.019189+05:30',
        'state': 'Running',
        'score': '0.00',
        'total_questions': 1,
        'correct_count': 0,
        'incorrect_count': 0,
        'questionnaires': [
          {
            'subjects': <int>[],
            'no_of_questions': 1,
            'difficulty_levels': <String>[],
            'question_types': <String>[],
          },
        ],
        'remaining_time': null,
      };

      final dto = CustomExamAttemptDto.fromJson(json);

      expect(dto.id, 1);
      expect(dto.title, 'My Renamed Custom Test');
      expect(dto.userExamId, 134);
      expect(dto.remainingTime, isNull);
    });

    test(
      'parses exam_mode and questionnaire subjects and maps toAttemptDto()',
      () {
        final json = {
          'id': 1,
          'title': 'My Renamed Custom Test',
          'userexam_id': 134,
          'exam_mode': 'regular',
          'date': '2026-12-10T15:27:38.019189+05:30',
          'state': 'Running',
          'score': '0.00',
          'total_questions': 1,
          'correct_count': 0,
          'incorrect_count': 0,
          'questionnaires': [
            {
              'subjects': [12, 15],
              'no_of_questions': 1,
              'difficulty_levels': <String>[],
              'question_types': <String>[],
            },
          ],
          'remaining_time': '00:10:00',
        };

        final dto = CustomExamAttemptDto.fromJson(json);

        expect(dto.id, 1);
        expect(dto.userExamId, 134);
        expect(dto.examMode, 'regular');
        expect(dto.isQuizMode, isFalse);
        expect(dto.remainingTime, '00:10:00');
        expect(dto.questionnaires.first.subjects, [12, 15]);

        final attemptDto = dto.toAttemptDto();
        expect(attemptDto.id, 134);
        expect(attemptDto.userExamId, 134);
        expect(attemptDto.activeId, 134);
        expect(attemptDto.isQuizMode, isFalse);
        expect(attemptDto.remainingTime, '00:10:00');
      },
    );

    test('sets isQuizMode true when exam_mode is quiz', () {
      final dto = CustomExamAttemptDto.fromJson({
        'id': 2,
        'userexam_id': 200,
        'title': 'Quiz Drill',
        'state': 'Running',
        'exam_mode': 'quiz',
      });

      expect(dto.isQuizMode, isTrue);
      expect(dto.effectiveExamMode, 'quiz');
      expect(dto.activeId, 200);
      expect(dto.toAttemptDto().isQuizMode, isTrue);
      expect(dto.toAttemptDto().attemptType, AttemptDto.attemptTypeQuiz);
      expect(dto.toAttemptDto().activeId, 200);
    });

    test(
      'defaults missing exam_mode without remainingTime to quiz across helpers',
      () {
        final dto = CustomExamAttemptDto.fromJson({
          'id': 3,
          'exam_id': 77,
          'title': 'Legacy Attempt',
          'state': 'Running',
        });

        expect(dto.examMode, isNull);
        expect(dto.effectiveExamMode, 'quiz');
        expect(dto.isQuizMode, isTrue);
        expect(dto.activeId, 3);
        expect(dto.reviewId, 77);
        expect(dto.toAttemptDto().attemptType, AttemptDto.attemptTypeQuiz);
      },
    );

    test(
      'infers regular mode when exam_mode is missing but remaining_time is positive',
      () {
        final dto = CustomExamAttemptDto.fromJson({
          'id': 4,
          'userexam_id': 400,
          'title': 'Legacy Timed Attempt',
          'state': 'Running',
          'remaining_time': '00:08:30',
        });

        expect(dto.examMode, isNull);
        expect(dto.effectiveExamMode, CustomExamAttemptDto.examModeRegular);
        expect(dto.isQuizMode, isFalse);
        expect(dto.toAttemptDto().attemptType, AttemptDto.attemptTypeRegular);

        final mmssDto = CustomExamAttemptDto.fromJson({
          'id': 5,
          'title': 'Legacy MM:SS Timed Attempt',
          'state': 'Running',
          'remaining_time': '18:32',
        });
        expect(mmssDto.effectiveExamMode, CustomExamAttemptDto.examModeRegular);
        expect(mmssDto.isQuizMode, isFalse);
      },
    );

    test(
      'falls back to quiz when exam_mode is missing and remaining_time is expired zero',
      () {
        final dto = CustomExamAttemptDto.fromJson({
          'id': 6,
          'userexam_id': 600,
          'title': 'Expired Legacy Attempt',
          'state': 'Running',
          'remaining_time': '00:00:00',
        });

        expect(dto.examMode, isNull);
        expect(dto.effectiveExamMode, CustomExamAttemptDto.examModeQuiz);
        expect(dto.isQuizMode, isTrue);
        expect(dto.toAttemptDto().attemptType, AttemptDto.attemptTypeQuiz);
      },
    );

    test(
      'handles empty, single, and unknown-key map questionnaires without throwing',
      () {
        final emptyMapDto = CustomExamAttemptDto.fromJson({
          'id': 857984,
          'title': null,
          'userexam_id': 19206936,
          'state': 'Running',
          'score': '0.00',
          'total_questions': 0,
          'correct_count': 0,
          'incorrect_count': 0,
          'questionnaires': <String, dynamic>{},
          'remaining_time': '00:00:00',
          'exam_mode': 'quiz',
        });

        expect(emptyMapDto.id, 857984);
        expect(emptyMapDto.title, '');
        expect(emptyMapDto.questionnaires, isEmpty);
        expect(emptyMapDto.calculatedTotalQuestions, 0);

        final singleMapDto = CustomExamAttemptDto.fromJson({
          'id': 857985,
          'title': 'Single Map',
          'state': 'Completed',
          'questionnaires': {
            'subjects': [10],
            'no_of_questions': 15,
            'difficulty_levels': ['E'],
            'question_types': ['MCQ'],
          },
        });

        expect(singleMapDto.questionnaires.length, 1);
        expect(singleMapDto.questionnaires.first.subjects, [10]);
        expect(singleMapDto.questionnaires.first.noOfQuestions, 15);
        expect(singleMapDto.questionnaires.first.difficultyLevel, ['Easy']);

        final unknownMapDto = CustomExamAttemptDto.fromJson({
          'id': 857986,
          'title': 'Unknown Map',
          'state': 'Completed',
          'questionnaires': {'unexpected_key': true},
        });

        expect(unknownMapDto.questionnaires, isEmpty);
      },
    );

    test(
      'parses serialized subjects, wraps bare string types, and guards non-list fields',
      () {
        final dto = CustomExamAttemptDto.fromJson({
          'id': 845363,
          'title': 'Oct 23, 2026 E',
          'userexam_id': 19014840,
          'state': 'Completed',
          'total_questions': 60,
          'questionnaires': [
            {
              'subjects': [
                {
                  'model': 'subjects.subject',
                  'pk': 814,
                  'fields': {'name': 'PHYSICS', 'slug': 'physics'},
                },
                {'id': '920'},
                '105',
              ],
              'no_of_questions': 60,
              'difficulty_levels': <String, dynamic>{},
              'question_types': 'MCQ',
            },
          ],
        });

        expect(dto.questionnaires.length, 1);
        expect(dto.questionnaires.first.subjects, [814, 920, 105]);
        expect(dto.questionnaires.first.difficultyLevel, isEmpty);
        expect(dto.questionnaires.first.questionTypes, ['MCQ']);

        final bareDifficulty = CustomExamQuestionnaireDto.fromJson({
          'difficulty_level': 'E',
          'question_type': '   ',
        });
        expect(bareDifficulty.difficultyLevel, ['Easy']);
        expect(bareDifficulty.questionTypes, isEmpty);
      },
    );

    test('ExamDto.copyWith updates duration while preserving fields', () {
      const original = ExamDto(
        id: '10',
        slug: 'custom-10',
        title: 'Custom Exam',
        duration: '00:00:00',
        questionCount: 25,
        attemptsUrl: '/attempts',
        allowRetake: false,
        enableQuizMode: true,
      );

      final updated = original.copyWith(duration: '00:15:00');

      expect(updated.duration, '00:15:00');
      expect(updated.id, original.id);
      expect(updated.slug, original.slug);
      expect(updated.title, original.title);
      expect(updated.questionCount, original.questionCount);
      expect(updated.attemptsUrl, original.attemptsUrl);
      expect(updated.allowRetake, isFalse);
      expect(updated.enableQuizMode, isTrue);
    });
  });
}
