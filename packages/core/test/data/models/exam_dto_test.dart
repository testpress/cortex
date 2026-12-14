import 'package:core/data/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExamDto.fromJson and toJson', () {
    for (final setting in [true, false, null]) {
      test('round-trips continuous timer setting $setting', () {
        final dto = ExamDto.fromJson({
          'id': 45684,
          if (setting != null) 'enforce_continuous_timer': setting,
        });

        expect(dto.enforceContinuousTimer, setting);
        expect(ExamDto.fromJson(dto.toJson()).enforceContinuousTimer, setting);
      });
    }

    test('treats an explicit null continuous timer setting as disabled', () {
      final dto = ExamDto.fromJson({'enforce_continuous_timer': null});

      expect(dto.enforceContinuousTimer, isFalse);
      expect(dto.pausesTimer, isTrue);
    });

    test('parses allow_preemptive_section_ending when true', () {
      final json = <String, dynamic>{
        'id': 45684,
        'title': 'RRB CLERK PRELIMS',
        'duration': '0:45:00',
        'allow_preemptive_section_ending': true,
      };

      final dto = ExamDto.fromJson(json);

      expect(dto.id, '45684');
      expect(dto.allowPreemptiveSectionEnding, isTrue);
      expect(dto.toJson()['allow_preemptive_section_ending'], isTrue);
    });

    test('parses allow_preemptive_section_ending when false', () {
      final json = <String, dynamic>{
        'id': 45684,
        'title': 'RRB CLERK PRELIMS',
        'duration': '0:45:00',
        'allow_preemptive_section_ending': false,
      };

      final dto = ExamDto.fromJson(json);

      expect(dto.allowPreemptiveSectionEnding, isFalse);
      expect(dto.toJson()['allow_preemptive_section_ending'], isFalse);
    });

    test(
      'defaults allow_preemptive_section_ending to false when missing or null',
      () {
        final json = <String, dynamic>{
          'id': 45684,
          'title': 'RRB CLERK PRELIMS',
          'duration': '0:45:00',
        };

        final dto = ExamDto.fromJson(json);

        expect(dto.allowPreemptiveSectionEnding, isFalse);
        expect(dto.toJson()['allow_preemptive_section_ending'], isFalse);
      },
    );
  });
}
