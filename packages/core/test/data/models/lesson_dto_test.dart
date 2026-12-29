import 'package:core/data/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exam details carry the explicit skip option into cached exam data', () {
    final lesson = LessonDto.fromJson({
      'id': '1',
      'content_type': 'exam',
      'enable_explicit_skip_option': true,
      'exam': {'id': '2'},
    });
    expect(lesson.exam?.enableExplicitSkipOption, isTrue);
    final exam = ExamDto.fromJson(lesson.exam!.toJson()).copyWith();
    expect(exam.enableExplicitSkipOption, isTrue);
    expect(ExamDto.fromJson({'id': '2'}).enableExplicitSkipOption, isFalse);
  });

  group('LessonDto.fromJson — progressStatus derivation', () {
    /// Minimal valid JSON for a lesson with no attempts.
    /// [contentType] must be a string that matches the parser's contains() checks:
    /// 'exam', 'video', 'live', 'notes', etc.
    Map<String, dynamic> lessonJson({
      int attemptsCount = 0,
      int pausedAttemptsCount = 0,
      String? state,
      String contentType = 'exam',
    }) => {
      'id': '1',
      'title': 'Sample Lesson',
      'content_type': contentType,
      'active': true,
      'attempts_count': attemptsCount,
      'paused_attempts_count': pausedAttemptsCount,
      // ignore: use_null_aware_elements
      if (state != null) 'state': state,
    };

    test(
      'exam with attempts_count > 0 and no explicit state is marked completed',
      () {
        final dto = LessonDto.fromJson(lessonJson(attemptsCount: 1));

        expect(dto.progressStatus, LessonProgressStatus.completed);
        expect(dto.hasAttempts, true);
      },
    );

    test('exam with attempts_count == 0 keeps notStarted status', () {
      final dto = LessonDto.fromJson(lessonJson(attemptsCount: 0));

      expect(dto.progressStatus, LessonProgressStatus.notStarted);
      expect(dto.hasAttempts, false);
    });

    test('parses expiry fields correctly (start, end, has_ended)', () {
      final json = lessonJson();
      json['start'] = '2023-01-01T00:00:00Z';
      json['end'] = '2023-12-31T23:59:59Z';
      json['has_ended'] = true;

      final dto = LessonDto.fromJson(json);

      expect(dto.start, '2023-01-01T00:00:00Z');
      expect(dto.end, '2023-12-31T23:59:59Z');
      expect(dto.hasEnded, true);
    });

    test('defaults expiry fields when missing', () {
      final dto = LessonDto.fromJson(lessonJson());

      expect(dto.start, isNull);
      expect(dto.end, isNull);
      expect(dto.hasEnded, false);
    });

    test('falls back to start_date when start is absent', () {
      final json = lessonJson();
      json['start_date'] = '2024-05-01T10:00:00Z';

      final dto = LessonDto.fromJson(json);

      expect(dto.start, '2024-05-01T10:00:00Z');
    });

    test('prefers start over start_date when both are present', () {
      final json = lessonJson();
      json['start'] = '2024-05-01T10:00:00Z';
      json['start_date'] = '2024-06-01T10:00:00Z';

      final dto = LessonDto.fromJson(json);

      expect(dto.start, '2024-05-01T10:00:00Z');
    });

    test(
      'exam with attempts_count > 0 and explicit state=completed remains completed',
      () {
        final dto = LessonDto.fromJson(
          lessonJson(attemptsCount: 2, state: 'completed'),
        );

        expect(dto.progressStatus, LessonProgressStatus.completed);
      },
    );

    test('video with attempts_count > 0 is NOT promoted to completed '
        '— only non-video types use the attempts_count override', () {
      final dto = LessonDto.fromJson(
        lessonJson(attemptsCount: 5, contentType: 'video'),
      );

      // Video lessons must not be promoted by attempts_count.
      expect(dto.progressStatus, isNot(LessonProgressStatus.completed));
    });

    test('video parser captures root uuid and leaves contentUrl null', () {
      final dto = LessonDto.fromJson({
        ...lessonJson(contentType: 'video'),
        'uuid': 'video-uuid-123',
      });

      expect(dto.uuid, 'video-uuid-123');
      expect(dto.contentUrl, isNull);
    });

    test(
      'live-stream with attempts_count > 0 is NOT promoted to completed',
      () {
        final dto = LessonDto.fromJson(
          lessonJson(attemptsCount: 2, contentType: 'live'),
        );

        expect(dto.progressStatus, isNot(LessonProgressStatus.completed));
      },
    );

    test(
      'exam with only paused attempts is NOT marked completed and hasAttempts is false',
      () {
        final dto = LessonDto.fromJson(
          lessonJson(attemptsCount: 1, pausedAttemptsCount: 1),
        );

        expect(dto.progressStatus, LessonProgressStatus.notStarted);
        expect(dto.hasAttempts, false);
      },
    );

    test(
      'exam with mixed paused and completed attempts is marked completed and hasAttempts is true',
      () {
        final dto = LessonDto.fromJson(
          lessonJson(attemptsCount: 2, pausedAttemptsCount: 1),
        );

        expect(dto.progressStatus, LessonProgressStatus.completed);
        expect(dto.hasAttempts, true);
      },
    );

    test(
      'mergeWith does not re-promote a paused-only exam after fromJson re-parse',
      () {
        // fromJson sees attempts_count=1, paused_attempts_count=1 (paused-only)
        final fresh = LessonDto.fromJson({
          'id': '1',
          'content_type': 'exam',
          'active': true,
          'attempts_count': 1,
          'paused_attempts_count': 1,
        });
        // Sync sets authoritative notStarted
        final synced = fresh.copyWith(
          hasAttempts: false,
          progressStatus: LessonProgressStatus.notStarted,
        );
        // Next refreshLessons re-parses and merges
        final merged = fresh.mergeWith(synced);
        expect(merged.hasAttempts, false);
        expect(merged.progressStatus, LessonProgressStatus.notStarted);
      },
    );

    test(
      'mergeWith clears isScheduled when fresh detail has isDetailFetched: true and isScheduled: false',
      () {
        final cachedScheduled = LessonDto.fromJson({
          'error_code': 'scheduled',
          'message': 'Scheduled for 10 AM',
        }).copyWith(id: '1', isDetailFetched: true);

        expect(cachedScheduled.isScheduled, true);

        final freshActive = LessonDto.fromJson({
          'id': '1',
          'title': 'Active Stream',
          'content_type': 'Live Stream',
          'uuid': 'stream-uuid',
          'live_stream': {'status': 'running'},
        }).copyWith(isDetailFetched: true);

        expect(freshActive.isScheduled, false);

        final merged = freshActive.mergeWith(cachedScheduled);
        expect(merged.isScheduled, false);
        expect(merged.scheduledMessage, isNull);
      },
    );

    test(
      'mergeWith preserves fresh exam over cached exam (end-date freshness)',
      () {
        // Simulates refreshLesson: updated.mergeWith(existing)
        // updated = fresh network detail with a real end_date
        final freshExam = ExamDto(
          id: 'exam-1',
          title: 'Final Exam',
          duration: '01:00:00',
          questionCount: 50,
          attemptsUrl: 'https://example.com/attempts',
          startDate: '2026-09-10T10:00:00Z',
          endDate: '2026-09-12T10:00:00Z',
        );
        final fresh = LessonDto.fromJson({
          'id': '1',
          'content_type': 'exam',
          'active': true,
        }).copyWith(exam: freshExam, isDetailFetched: true);

        // existing = stale DB cache — exam stored before end_date was set
        final staleExam = ExamDto(
          id: 'exam-1',
          title: 'Final Exam',
          duration: '01:00:00',
          questionCount: 50,
          attemptsUrl: 'https://example.com/attempts',
          startDate: '2026-09-10T10:00:00Z',
          endDate: null,
        );
        final existing = LessonDto.fromJson({
          'id': '1',
          'content_type': 'exam',
          'active': true,
        }).copyWith(exam: staleExam);

        final merged = fresh.mergeWith(existing);

        expect(merged.exam?.endDate, '2026-09-12T10:00:00Z');
        expect(merged.exam?.id, 'exam-1');
      },
    );

    test('mergeWith falls back to cached exam when fresh exam is null', () {
      // List-endpoint lesson has no exam object; cached detail does.
      // Fresh null must not clobber a valid cached exam.
      final cachedExam = ExamDto(
        id: 'exam-2',
        title: 'Mock Test',
        duration: '00:30:00',
        questionCount: 25,
        attemptsUrl: 'https://example.com/attempts2',
        endDate: '2026-09-15T18:00:00Z',
      );
      final fresh = LessonDto.fromJson({
        'id': '2',
        'content_type': 'exam',
        'active': true,
      });

      final existing = LessonDto.fromJson({
        'id': '2',
        'content_type': 'exam',
        'active': true,
      }).copyWith(exam: cachedExam, isDetailFetched: true);

      final merged = fresh.mergeWith(existing);

      expect(merged.exam?.endDate, '2026-09-15T18:00:00Z');
      expect(merged.exam?.id, 'exam-2');
    });

    // ExamPrescreen call site: fetchedLesson.mergeWith(widget.lesson)
    // `this` = fresh v2.4 detail, `other` = stale v2.5 list snapshot.

    test('mergeWith at ExamPrescreen call site: fresh fetchedLesson exam wins '
        'over stale widget.lesson exam', () {
      // Simulates fetchedLesson.mergeWith(widget.lesson)
      // fetchedLesson (this) = fresh v2.4 detail with a real end_date
      final freshExam = ExamDto(
        id: 'exam-3',
        title: 'Physics Mock',
        duration: '02:00:00',
        questionCount: 100,
        attemptsUrl: 'https://example.com/attempts3',
        startDate: '2026-09-11T09:00:00Z',
        endDate: '2026-09-14T18:00:00Z', // correct fresh end date
      );
      final fetchedLesson = LessonDto.fromJson({
        'id': '3',
        'content_type': 'exam',
        'active': true,
      }).copyWith(exam: freshExam, isDetailFetched: true);

      // widget.lesson (other) = stale v2.5 list snapshot — end_date not yet
      // set on the server when the list was fetched
      final staleExam = ExamDto(
        id: 'exam-3',
        title: 'Physics Mock',
        duration: '02:00:00',
        questionCount: 100,
        attemptsUrl: 'https://example.com/attempts3',
        startDate: '2026-09-11T09:00:00Z',
        endDate: null, // stale — no end date in the list snapshot
      );
      final widgetLesson = LessonDto.fromJson({
        'id': '3',
        'content_type': 'exam',
        'active': true,
      }).copyWith(exam: staleExam);

      final merged = fetchedLesson.mergeWith(widgetLesson);

      // Fresh exam must win: the correct end_date is preserved.
      expect(merged.exam?.endDate, '2026-09-14T18:00:00Z');
      expect(merged.exam?.id, 'exam-3');
    });

    test(
      'mergeWith at ExamPrescreen call site: falls back to widget.lesson exam '
      'when fetchedLesson has no exam object',
      () {
        // Simulates fetchedLesson.mergeWith(widget.lesson)
        // fetchedLesson (this) = v2.4 response with no exam field
        final fetchedLesson = LessonDto.fromJson({
          'id': '4',
          'content_type': 'exam',
          'active': true,
        }).copyWith(isDetailFetched: true); // exam is null

        // widget.lesson (other) = v2.5 list had the exam with its end_date
        final widgetExam = ExamDto(
          id: 'exam-4',
          title: 'Chemistry Test',
          duration: '01:30:00',
          questionCount: 60,
          attemptsUrl: 'https://example.com/attempts4',
          startDate: '2026-09-11T10:00:00Z',
          endDate: '2026-09-20T10:00:00Z',
        );
        final widgetLesson = LessonDto.fromJson({
          'id': '4',
          'content_type': 'exam',
          'active': true,
        }).copyWith(exam: widgetExam);

        final merged = fetchedLesson.mergeWith(widgetLesson);

        // Fallback to widget.lesson exam — must not lose the end_date.
        expect(merged.exam?.endDate, '2026-09-20T10:00:00Z');
        expect(merged.exam?.id, 'exam-4');
      },
    );
  });

  group('LessonDto.fromJson — liveStream parsing', () {
    test('should parse Jitsi/Fermion provider and stream URL correctly', () {
      final json = {
        'id': '10',
        'title': 'Fermion Live',
        'content_type': 'Live Stream',
        'uuid': '123-abc',
        'live_stream': {
          'provider': 'Fermion',
          'stream_url': 'https://fermion.embed/123',
          'chat_embed_url': 'https://fermion.chat/123',
          'status': 'running',
          'duration': '60.5',
          'show_recorded_video': true,
        },
      };

      final dto = LessonDto.fromJson(json);
      expect(dto.liveStreamProvider, 'Fermion');
      expect(dto.contentUrl, 'https://fermion.embed/123');
      expect(dto.chatEmbedUrl, 'https://fermion.chat/123');
      expect(dto.streamStatus, 'running');
      expect(dto.duration, '60 min');
      expect(dto.showRecordedVideo, true);
    });

    test(
      'should parse TpStreams provider and stream URL fallback correctly',
      () {
        final json = {
          'id': '11',
          'title': 'TpStreams Live',
          'content_type': 'Live Stream',
          'uuid': 'tpstreams-uuid',
          'live_stream': {
            'provider': 'TpStreams',
            'stream_url': 'https://tpstreams.video/fallback',
          },
        };

        final dto = LessonDto.fromJson(json);
        expect(dto.liveStreamProvider, 'TpStreams');
        expect(dto.uuid, 'tpstreams-uuid');
        expect(dto.contentUrl, isNull);
      },
    );

    test('should handle missing live_stream object by falling back', () {
      final json = {
        'id': '12',
        'title': 'Fallback Live',
        'content_type': 'Live Stream',
        'uuid': 'some-uuid',
      };

      final dto = LessonDto.fromJson(json);
      expect(dto.liveStreamProvider, isNull);
      expect(dto.uuid, 'some-uuid');
      expect(dto.contentUrl, isNull);
    });

    test(
      'should parse transcoding_status correctly and identify processing state',
      () {
        final jsonCompleted = {
          'id': '13',
          'title': 'Transcoded Video',
          'content_type': 'video',
          'video': {'transcoding_status': 'Completed'},
        };

        final dtoCompleted = LessonDto.fromJson(jsonCompleted);
        expect(dtoCompleted.transcodingStatus, 'Completed');
        expect(dtoCompleted.isTranscodingCompleted, true);
        expect(dtoCompleted.isTranscodingProcessing, false);

        final jsonProcessing = {
          'id': '14',
          'title': 'Processing Video',
          'content_type': 'video',
          'video': {'transcoding_status': 'Processing'},
        };

        final dtoProcessing = LessonDto.fromJson(jsonProcessing);
        expect(dtoProcessing.transcodingStatus, 'Processing');
        expect(dtoProcessing.isTranscodingCompleted, false);
        expect(dtoProcessing.isTranscodingProcessing, true);
      },
    );
  });

  group('LessonDto — isLocked parsing and mergeWith', () {
    test('parses is_locked: true even when active: true', () {
      final json = {
        'id': '101',
        'title': 'Locked Exam',
        'content_type': 'exam',
        'active': true,
        'is_locked': true,
      };

      final dto = LessonDto.fromJson(json);
      expect(dto.isLocked, true);
    });

    test('parses is_locked: false when explicitly false', () {
      final json = {
        'id': '102',
        'title': 'Unlocked Exam',
        'content_type': 'exam',
        'active': true,
        'is_locked': false,
      };

      final dto = LessonDto.fromJson(json);
      expect(dto.isLocked, false);
    });

    test('parses camelCase isLocked fallback', () {
      final json = {
        'id': '103',
        'title': 'Locked Lesson',
        'content_type': 'video',
        'isLocked': true,
      };

      final dto = LessonDto.fromJson(json);
      expect(dto.isLocked, true);
    });

    test('defaults isLocked to false when omitted', () {
      final json = {
        'id': '104',
        'title': 'Omitted Lock',
        'content_type': 'video',
      };

      final dto = LessonDto.fromJson(json);
      expect(dto.isLocked, false);
    });

    test('mergeWith respects fresh server lock state', () {
      final cachedUnlocked = LessonDto.fromJson({
        'id': '105',
        'title': 'Lesson',
        'content_type': 'exam',
        'is_locked': false,
      });

      final freshLocked = LessonDto.fromJson({
        'id': '105',
        'title': 'Lesson',
        'content_type': 'exam',
        'is_locked': true,
      });

      // When fresh is locked and cached was unlocked
      final merged1 = freshLocked.mergeWith(cachedUnlocked);
      expect(merged1.isLocked, true);

      // When fresh is unlocked and cached was locked (e.g. unlocked after completing prerequisite)
      final merged2 = cachedUnlocked.mergeWith(freshLocked);
      expect(merged2.isLocked, false);
    });

    group('isComplete', () {
      test('returns false for LessonType.test when exam is null', () {
        final dto = LessonDto.fromJson({
          'id': '201',
          'title': 'Test Summary',
          'content_type': 'Exam',
          'active': true,
        });

        expect(dto.type, LessonType.test);
        expect(dto.exam, isNull);
        expect(dto.isComplete, false);
      });

      test('returns true for LessonType.test when exam is not null', () {
        final dto =
            LessonDto.fromJson({
              'id': '202',
              'title': 'Test with Details',
              'content_type': 'Exam',
              'active': true,
            }).copyWith(
              exam: ExamDto(
                id: 'exam-202',
                title: 'Test with Details',
                duration: '01:00:00',
                questionCount: 10,
                attemptsUrl: 'https://example.com/attempts',
              ),
            );

        expect(dto.type, LessonType.test);
        expect(dto.exam, isNotNull);
        expect(dto.isComplete, true);
      });

      test('returns false for LessonType.assessment when exam is null', () {
        final dto = LessonDto.fromJson({
          'id': '203',
          'title': 'Assessment Summary',
          'content_type': 'Quiz',
          'active': true,
        });

        expect(dto.type, LessonType.assessment);
        expect(dto.exam, isNull);
        expect(dto.isComplete, false);
      });

      test('returns true for LessonType.assessment when exam is not null', () {
        final dto =
            LessonDto.fromJson({
              'id': '204',
              'title': 'Assessment with Details',
              'content_type': 'Quiz',
              'active': true,
            }).copyWith(
              exam: ExamDto(
                id: 'exam-204',
                title: 'Assessment with Details',
                duration: '00:15:00',
                questionCount: 5,
                attemptsUrl: 'https://example.com/attempts',
              ),
            );

        expect(dto.type, LessonType.assessment);
        expect(dto.exam, isNotNull);
        expect(dto.isComplete, true);
      });
    });

    group('LessonType.assignment support and safe merge', () {
      test('parses assignment content_type correctly with web content_url', () {
        final json = {
          'id': '101',
          'title': 'Math Project',
          'content_type': 'Assignment',
          'content_url': 'https://rays.testpress.in/chapters/math-ch1/101/',
          'chapter_slug': 'math-ch1',
          'chapter': 'math-ch1',
          'active': true,
        };

        final dto = LessonDto.fromJson(json);

        expect(dto.type, LessonType.assignment);
        expect(dto.title, 'Math Project');
        expect(dto.chapterSlug, 'math-ch1');
        expect(
          dto.contentUrl,
          'https://rays.testpress.in/chapters/math-ch1/101/',
        );
        expect(dto.isComplete, true);
      });

      test('ignores API url in assignment content_url', () {
        final json = {
          'id': '102',
          'title': 'History Assignment',
          'content_type': 'assignment',
          'content_url': 'https://rays.testpress.in/api/v2.5/contents/102/',
          'chapter': 'history-ch2',
          'active': true,
        };

        final dto = LessonDto.fromJson(json);

        expect(dto.type, LessonType.assignment);
        expect(dto.contentUrl, isNull);
        expect(dto.chapterSlug, 'history-ch2');
        expect(dto.isComplete, true);
      });

      test(
        'safe merge preserves assignment type, title, and contentUrl against incomplete detail',
        () {
          final initialDto = LessonDto.fromJson({
            'id': '103',
            'title': 'Science Practical',
            'content_type': 'Assignment',
            'content_url':
                'https://rays.testpress.in/chapters/science-lab/103/',
            'chapter_slug': 'science-lab',
            'active': true,
          });

          // Detail response where type is unknown and title/name is empty
          final incompleteDetailDto = LessonDto.fromJson({
            'id': '103',
            'title': '',
            'name': null,
            'content_type': null,
            'active': true,
          });

          final merged = incompleteDetailDto.mergeWith(initialDto);

          expect(merged.type, LessonType.assignment);
          expect(merged.title, 'Science Practical');
          expect(
            merged.contentUrl,
            'https://rays.testpress.in/chapters/science-lab/103/',
          );
        },
      );

      test(
        'mergeWith: fresh contentUrl wins over cached/stale contentUrl (e.g. refreshed presigned video/pdf url)',
        () {
          final cachedLesson = LessonDto.fromJson({
            'id': '201',
            'title': 'Chapter 1 PDF',
            'content_type': 'pdf',
            'content_url':
                'https://s3.amazonaws.com/bucket/old-expired-presigned-url?expires=1000',
            'active': true,
          });

          final freshLesson = LessonDto.fromJson({
            'id': '201',
            'title': 'Chapter 1 PDF',
            'content_type': 'pdf',
            'content_url':
                'https://s3.amazonaws.com/bucket/fresh-active-presigned-url?expires=9999',
            'active': true,
          });

          final merged = freshLesson.mergeWith(cachedLesson);

          expect(
            merged.contentUrl,
            'https://s3.amazonaws.com/bucket/fresh-active-presigned-url?expires=9999',
          );
        },
      );

      test(
        'mergeWith: falls back to cached contentUrl when fresh contentUrl is empty or null',
        () {
          final cachedLesson = LessonDto.fromJson({
            'id': '202',
            'title': 'Lecture Notes PDF',
            'content_type': 'pdf',
            'content_url': 'https://example.com/cached.pdf',
            'active': true,
          });

          final freshLessonEmptyUrl = LessonDto.fromJson({
            'id': '202',
            'title': 'Lecture Notes PDF',
            'content_type': 'pdf',
            'content_url': '',
            'active': true,
          });

          final merged = freshLessonEmptyUrl.mergeWith(cachedLesson);

          expect(merged.contentUrl, 'https://example.com/cached.pdf');
        },
      );

      test(
        'parses live class detail endpoint with status "live" and "join_url"',
        () {
          final json = {
            'id': 111,
            'title': 'Exam Review Discussion',
            'start': '2026-10-05T15:42:47+05:30',
            'end': null,
            'duration': 60,
            'status': 'live',
            'course_id': 3,
            'meeting_id': '6ac37839213a21dbb899e368',
            'provider': 'Fermion',
            'is_chapter_content': true,
            'detail_url':
                'https://cortexlms.testpress.in/api/v3/live-classes/contents/111/',
            'uuid': 'OmZY5wYUGlY',
            'join_url':
                'https://cortex.fermion.app/embed/live-session?token=abc',
            'show_recorded_video': true,
          };

          final dto = LessonDto.fromJson(json);

          expect(dto.type, LessonType.liveStream);
          expect(dto.isFermion, true);
          expect(dto.streamStatus, 'live');
          expect(dto.isStreamRunning, true);
          expect(dto.isStreamCompleted, false);
          expect(
            dto.contentUrl,
            'https://cortex.fermion.app/embed/live-session?token=abc',
          );
          expect(dto.isChapterContent, true);
        },
      );

      test(
        'parses TpStreams live class detail and checks isChapterContent for background hydration',
        () {
          final json = {
            'id': 251197,
            'title': 'BINOMIAL THEOREM LIVE PART-04',
            'start': '2026-10-18T15:01:00+05:30',
            'end': null,
            'duration': 180,
            'status': 'live',
            'course_id': 971,
            'meeting_id': '6Rg6enGaJ6H',
            'provider': 'TpStreams',
            'is_chapter_content': true,
            'detail_url':
                'https://www.raysonlineportal.in/api/v3/live-classes/contents/251197/',
            'uuid': '7TzkZaA2AYm',
            'join_url':
                'https://d2a0lhgw3cuuqb.cloudfront.net/live/d5e6zm/6Rg6enGaJ6H/video.m3u8',
            'password': null,
            'access_token': null,
            'show_recorded_video': true,
            'has_recording_expired': false,
          };

          final dto = LessonDto.fromJson(json);

          expect(dto.type, LessonType.liveStream);
          expect(dto.id, '251197');
          expect(dto.isChapterContent, true);
          expect(dto.uuid, '7TzkZaA2AYm');
          expect(dto.chatEmbedUrl, isNull);

          // Simulating merging with background content detail (which contains chatEmbedUrl)
          final contentDetailDto = const LessonDto(
            id: '251197',
            chapterId: 'ch-971-1',
            chapterTitle: 'Binomial Theorem',
            title: 'BINOMIAL THEOREM LIVE PART-04',
            type: LessonType.liveStream,
            duration: '180 min',
            progressStatus: LessonProgressStatus.notStarted,
            isLocked: false,
            orderIndex: 4,
            chatEmbedUrl: 'https://tpstreams.com/live/chat/6Rg6enGaJ6H',
            streamStatus: 'running',
          );

          final merged = contentDetailDto.mergeWith(dto);
          expect(
            merged.chatEmbedUrl,
            'https://tpstreams.com/live/chat/6Rg6enGaJ6H',
          );
          expect(merged.uuid, '7TzkZaA2AYm');
          expect(merged.chapterTitle, 'Binomial Theorem');
          expect(merged.courseId, '971');
        },
      );

      test(
        'preserves isChapterContent across toJson and fromJson roundtrip',
        () {
          final dto = LessonDto.fromJson({
            'id': '251197',
            'title': 'Sample Live Class',
            'is_chapter_content': true,
          });

          expect(dto.isChapterContent, true);

          final json = dto.toJson();
          expect(json['isChapterContent'], true);

          final roundtripped = LessonDto.fromJson(json);
          expect(roundtripped.isChapterContent, true);
        },
      );
    });

    group('Free preview logic', () {
      test('identifies preview when backend field free_preview is true', () {
        final dto = LessonDto.fromJson({
          'id': '102',
          'title': 'Unlocked Sample Lesson',
          'free_preview': true,
        });

        expect(dto.isFreePreview, true);
      });

      test(
        'returns false for isFreePreview when free_preview is false or omitted',
        () {
          final dtoFalse = LessonDto.fromJson({
            'id': '104',
            'title': 'Locked Content with free_preview false',
            'free_preview': false,
            'is_locked': true,
          });
          expect(dtoFalse.isFreePreview, false);

          final dtoOmitted = LessonDto.fromJson({
            'id': '105',
            'title': 'Locked Content without free_preview',
            'is_locked': true,
          });

          expect(dtoOmitted.isLocked, true);
          expect(dtoOmitted.isFreePreview, false);
        },
      );

      test(
        'mergeWith prefers newer isFreePreview flag, allowing revocation',
        () {
          final cachedWithPreview = LessonDto.fromJson({
            'id': '106',
            'title': 'Cached Lesson',
            'free_preview': true,
            'is_locked': true,
          });
          final updatedRevoked = LessonDto.fromJson({
            'id': '106',
            'title': 'Updated Lesson with Revoked Preview',
            'free_preview': false,
            'is_locked': true,
          });

          // Caller is the newer DTO (updated.mergeWith(cached))
          final mergedRevocation = updatedRevoked.mergeWith(cachedWithPreview);
          expect(mergedRevocation.isFreePreview, false);

          final updatedGranted = LessonDto.fromJson({
            'id': '107',
            'title': 'Updated Lesson with Granted Preview',
            'free_preview': true,
            'is_locked': true,
          });
          final cachedWithoutPreview = LessonDto.fromJson({
            'id': '107',
            'title': 'Cached Lesson without Preview',
            'free_preview': false,
            'is_locked': true,
          });

          final mergedGranted = updatedGranted.mergeWith(cachedWithoutPreview);
          expect(mergedGranted.isFreePreview, true);
        },
      );

      test(
        'mergeWith clears end, start, and hasEnded when fresh response has null end and hasEnded false',
        () {
          final cachedExpired = LessonDto.fromJson({
            'id': '108',
            'title': 'Expired Content',
            'start': '2026-01-01T00:00:00Z',
            'end': '2026-01-10T00:00:00Z',
            'has_ended': true,
          });
          final freshUnexpired = LessonDto.fromJson({
            'id': '108',
            'title': 'Expired Content',
            'start': null,
            'end': null,
            'has_ended': false,
          });

          final merged = freshUnexpired.mergeWith(cachedExpired);
          expect(merged.start, isNull);
          expect(merged.end, isNull);
          expect(merged.hasEnded, isFalse);
          expect(merged.isExpired, isFalse);
        },
      );
    });
  });

  group('LessonDto.hasJoinableZoomSource', () {
    test('returns true when conferenceId is present and non-empty', () {
      final dto = LessonDto.fromJson({
        'id': '1',
        'title': 'Zoom Class',
        'content_type': 'video_conference',
        'conference_id': '123456789',
      });
      expect(dto.hasJoinableZoomSource, isTrue);
    });

    test('returns true when contentUrl is present and non-empty', () {
      final dto = LessonDto.fromJson({
        'id': '2',
        'title': 'Zoom Class',
        'content_type': 'video_conference',
        'join_url': 'https://app.zoom.us/wc/123/join',
      });
      expect(dto.hasJoinableZoomSource, isTrue);
    });

    test(
      'returns false when both conferenceId and contentUrl are missing or empty',
      () {
        final dto = LessonDto.fromJson({
          'id': '3',
          'title': 'Zoom Class',
          'content_type': 'video_conference',
          'conference_id': '',
          'join_url': '',
        });
        expect(dto.hasJoinableZoomSource, isFalse);
      },
    );

    test(
      'returns false when conferenceId and contentUrl contain only whitespace',
      () {
        final dto = LessonDto.fromJson({
          'id': '4',
          'title': 'Zoom Class',
          'content_type': 'video_conference',
          'conference_id': '   ',
          'join_url': '   ',
        });
        expect(dto.hasJoinableZoomSource, isFalse);
      },
    );
  });
  test('isExpired', () {
    const t = LessonType.test, a = LessonType.assessment, v = LessonType.video;
    const c = LessonProgressStatus.completed,
        i = LessonProgressStatus.inProgress,
        n = LessonProgressStatus.notStarted;
    m(x, y, z) => LessonDto(
      id: '1',
      chapterId: '1',
      title: 'T',
      type: x,
      progressStatus: y,
      isLocked: false,
      duration: '',
      orderIndex: 1,
      hasEnded: true,
      hasAttempts: z,
    );
    expect(m(t, c, false).isExpired, isFalse);
    expect(m(a, i, true).isExpired, isFalse);
    expect(m(t, n, false).isExpired, isTrue);
    expect(m(v, c, false).isExpired, isTrue);
  });

  group('LessonDto.isLearnlensAiAvailable', () {
    LessonDto pdfLesson({
      bool isAiEnabled = false,
      bool canEnableLearnlensAi = false,
      String? learnlensAssetStatus,
    }) => LessonDto(
      id: '10',
      chapterId: '1',
      title: 'PDF Lesson',
      type: LessonType.pdf,
      progressStatus: LessonProgressStatus.notStarted,
      isLocked: false,
      duration: '',
      orderIndex: 1,
      isAiEnabled: isAiEnabled,
      canEnableLearnlensAi: canEnableLearnlensAi,
      learnlensAssetStatus: learnlensAssetStatus,
    );

    test(
      'returns true only when AI is enabled and asset status is completed',
      () {
        expect(
          pdfLesson(
            isAiEnabled: true,
            canEnableLearnlensAi: true,
            learnlensAssetStatus: 'Completed',
          ).isLearnlensAiAvailable,
          isTrue,
        );
        expect(
          pdfLesson(
            isAiEnabled: true,
            canEnableLearnlensAi: true,
            learnlensAssetStatus: 'completed',
          ).isLearnlensAiAvailable,
          isTrue,
        );
      },
    );

    test('returns false when AI is disabled or asset is not processed', () {
      expect(
        pdfLesson(
          isAiEnabled: false,
          canEnableLearnlensAi: true,
          learnlensAssetStatus: 'Completed',
        ).isLearnlensAiAvailable,
        isFalse,
      );
      expect(
        pdfLesson(
          isAiEnabled: true,
          canEnableLearnlensAi: false,
          learnlensAssetStatus: 'Completed',
        ).isLearnlensAiAvailable,
        isFalse,
      );
      expect(
        pdfLesson(
          isAiEnabled: true,
          canEnableLearnlensAi: true,
          learnlensAssetStatus: 'Processing',
        ).isLearnlensAiAvailable,
        isFalse,
      );
      expect(
        pdfLesson(
          isAiEnabled: true,
          canEnableLearnlensAi: true,
          learnlensAssetStatus: null,
        ).isLearnlensAiAvailable,
        isFalse,
      );
    });

    test(
      'isPdfAiAvailable requires LessonType.pdf and isLearnlensAiAvailable',
      () {
        expect(
          pdfLesson(
            isAiEnabled: true,
            canEnableLearnlensAi: true,
            learnlensAssetStatus: 'Completed',
          ).isPdfAiAvailable,
          isTrue,
        );
        expect(
          pdfLesson(
            isAiEnabled: true,
            canEnableLearnlensAi: true,
            learnlensAssetStatus: 'Completed',
          ).copyWith(type: LessonType.video).isPdfAiAvailable,
          isFalse,
        );
      },
    );
  });
}
