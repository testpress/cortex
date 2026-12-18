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
  });
}
