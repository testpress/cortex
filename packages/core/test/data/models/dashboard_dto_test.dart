import 'package:flutter_test/flutter_test.dart';
import 'package:core/data/models/dashboard_dto.dart';
import 'package:core/data/models/lesson_dto.dart';

void main() {
  group('DashboardContentDto', () {
    test('mapContentType maps string types correctly to LessonType', () {
      expect(DashboardContentDto.mapContentType('video'), LessonType.video);
      expect(
        DashboardContentDto.mapContentType('PDF_DOCUMENT'),
        LessonType.pdf,
      );
      expect(
        DashboardContentDto.mapContentType('html_notes'),
        LessonType.notes,
      );
      expect(DashboardContentDto.mapContentType('notes'), LessonType.notes);
      expect(
        DashboardContentDto.mapContentType('online_test'),
        LessonType.test,
      );
      expect(DashboardContentDto.mapContentType('exam'), LessonType.test);
      expect(
        DashboardContentDto.mapContentType('assessment'),
        LessonType.assessment,
      );
      expect(
        DashboardContentDto.mapContentType('quick_quiz'),
        LessonType.assessment,
      );
      expect(
        DashboardContentDto.mapContentType('live_stream'),
        LessonType.liveStream,
      );
      expect(
        DashboardContentDto.mapContentType('attachment_file'),
        LessonType.attachment,
      );
      expect(
        DashboardContentDto.mapContentType('embed_widget'),
        LessonType.embedContent,
      );
      expect(
        DashboardContentDto.mapContentType('unknown_xyz'),
        LessonType.unknown,
      );
    });

    group('toLessonDto', () {
      test('maps fields correctly to LessonDto', () {
        final content = DashboardContentDto(
          id: 'lesson-123',
          title: 'Introduction to Flutter',
          contentType: LessonType.video,
          chapterId: 'chap-456',
          chapterTitle: 'Flutter Basics',
          totalDuration: '15 min',
          remainingDuration: '5 min',
          progress: 50.0,
        );

        final lesson = content.toLessonDto();

        expect(lesson.id, 'lesson-123');
        expect(lesson.title, 'Introduction to Flutter');
        expect(lesson.type, LessonType.video);
        expect(lesson.chapterId, 'chap-456');
        expect(lesson.chapterTitle, 'Flutter Basics');
        expect(lesson.duration, '15 min');
        expect(lesson.isLocked, isFalse);
        expect(lesson.orderIndex, 0);
        expect(lesson.progressStatus, LessonProgressStatus.inProgress);
      });

      test('handles null chapterId and duration gracefully', () {
        final content = DashboardContentDto(
          id: 'lesson-999',
          title: 'Orphan Lesson',
          contentType: LessonType.pdf,
        );

        final lesson = content.toLessonDto();

        expect(lesson.id, 'lesson-999');
        expect(lesson.chapterId, '');
        expect(lesson.chapterTitle, isNull);
        expect(lesson.duration, '');
        expect(lesson.progressStatus, LessonProgressStatus.notStarted);
      });

      test('maps progress status accurately based on percentage', () {
        // null progress -> notStarted
        final nullProgress = DashboardContentDto(
          id: '1',
          title: 'T',
          contentType: LessonType.notes,
          progress: null,
        );
        expect(
          nullProgress.toLessonDto().progressStatus,
          LessonProgressStatus.notStarted,
        );

        // 0.0 progress -> notStarted
        final zeroProgress = DashboardContentDto(
          id: '2',
          title: 'T',
          contentType: LessonType.notes,
          progress: 0.0,
        );
        expect(
          zeroProgress.toLessonDto().progressStatus,
          LessonProgressStatus.notStarted,
        );

        // 50.0 progress -> inProgress
        final midProgress = DashboardContentDto(
          id: '3',
          title: 'T',
          contentType: LessonType.notes,
          progress: 50.0,
        );
        expect(
          midProgress.toLessonDto().progressStatus,
          LessonProgressStatus.inProgress,
        );

        // 100.0 progress -> completed
        final completeProgress = DashboardContentDto(
          id: '4',
          title: 'T',
          contentType: LessonType.notes,
          progress: 100.0,
        );
        expect(
          completeProgress.toLessonDto().progressStatus,
          LessonProgressStatus.completed,
        );

        // > 100.0 progress -> completed
        final overProgress = DashboardContentDto(
          id: '5',
          title: 'T',
          contentType: LessonType.notes,
          progress: 110.0,
        );
        expect(
          overProgress.toLessonDto().progressStatus,
          LessonProgressStatus.completed,
        );
      });
    });
  });

  group('DashboardResponseDto.fromJson', () {
    test('parses valid popular_products and recently_added_products', () {
      final dto = DashboardResponseDto.fromJson({
        'popular_products': {
          'products': [
            {
              'id': 3,
              'title': 'LSGS 2027 Gold Batch',
              'slug': 'lsgs-2027-gold-batch',
              'images': [
                {
                  'original': 'https://example.com/orig.jpg',
                  'medium': 'https://example.com/med.jpg',
                  'small': 'https://example.com/small.jpg',
                },
              ],
              'description_html': '<p>Desc</p>',
              'short_description': 'Short',
              'price': '4499.00',
            },
          ],
          'product_tags': [],
        },
        'recently_added_products': {
          'products': [
            {
              'id': 13,
              'title': 'Degree Prelims 2027 Batch',
              'slug': 'degree-prelims-2027-batch',
              'images': [
                {'original': null, 'medium': null, 'small': null},
              ],
              'price': '2999.00',
            },
          ],
        },
      });

      expect(dto.popularProducts.length, 1);
      expect(dto.popularProducts.first.id, 3);
      expect(dto.popularProducts.first.title, 'LSGS 2027 Gold Batch');
      expect(dto.popularProducts.first.slug, 'lsgs-2027-gold-batch');
      expect(dto.popularProducts.first.price, '4499.00');
      expect(dto.popularProducts.first.image, 'https://example.com/med.jpg');

      expect(dto.recentlyAddedProducts.length, 1);
      expect(dto.recentlyAddedProducts.first.id, 13);
      expect(
        dto.recentlyAddedProducts.first.title,
        'Degree Prelims 2027 Batch',
      );
      expect(dto.recentlyAddedProducts.first.image, isNull);
    });

    test('returns empty lists when product sections are missing or null', () {
      final dto = DashboardResponseDto.fromJson({'popular_products': null});

      expect(dto.popularProducts, isEmpty);
      expect(dto.recentlyAddedProducts, isEmpty);
    });

    test('returns empty lists and skips non-map entries when malformed', () {
      final dto = DashboardResponseDto.fromJson({
        'resume_learning': [],
        'whats_new': [],
        'completed_learning': [],
        'popular_products': 'not-a-map',
        'recently_added_products': {
          'products': [
            'not-a-map',
            42,
            {
              'id': 7,
              'title': 'Valid Product',
              'slug': 'valid-product',
              'price': '100.00',
            },
          ],
        },
      });

      expect(dto.popularProducts, isEmpty);
      expect(dto.recentlyAddedProducts.length, 1);
      expect(dto.recentlyAddedProducts.first.id, 7);
    });
  });
}
