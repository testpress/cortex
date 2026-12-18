import 'dart:io';

import 'package:core/data/data.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const answerUrl = '/api/v2.3/attempts/118688/questions/9774605/';
  const oldFile = 'institute/demo/questions/first.pdf';
  const newFile = 'institute/demo/questions/second.pdf';

  Map<String, dynamic> answerDetails(List<String> files) => {
    'id': 9774605,
    'files': [
      for (final key in files) {'url': 'https://cdn.testpress.example/$key'},
    ],
  };

  HttpDataSource sourceWith(
    Map<String, dynamic> Function(RequestOptions) respond, {
    bool Function(RequestOptions)? shouldFail,
  }) {
    final dio = Dio(BaseOptions(baseUrl: 'https://testpress.example'));
    addTearDown(() => dio.close(force: true));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          if (shouldFail?.call(request) ?? false) {
            handler.reject(
              DioException.badResponse(
                statusCode: 503,
                requestOptions: request,
                response: Response(requestOptions: request, statusCode: 503),
              ),
            );
            return;
          }
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: respond(request),
            ),
          );
        },
      ),
    );
    return HttpDataSource(dio: dio);
  }

  test(
    'loads translated review questions and submitted answers in one request',
    () async {
      final reviewUrl = ApiEndpoints.solutionsReview('118688');
      final requests = <String>[];
      final source = sourceWith((request) {
        requests.add(request.path);
        return {
          'results': [
            {
              'id': 9774605,
              'selected_answers': [12],
              'files': [
                {'url': 'https://cdn.testpress.example/$oldFile'},
              ],
              'question': {
                'id': 101,
                'language': 'en',
                'question_html': 'Question',
                'answers': [
                  {'id': 12, 'text_html': 'Answer', 'is_correct': true},
                ],
                'translations': [
                  {
                    'language': 'hi',
                    'question_html': 'प्रश्न',
                    'explanation': 'व्याख्या',
                    'answers': [
                      {'id': 12, 'text_html': 'उत्तर'},
                    ],
                  },
                ],
              },
            },
          ],
        };
      });

      final review = (await source.getReviewItems(reviewUrl)).single;
      final question = review.toQuestionDto().inLanguage('hi');

      expect(requests, ['/api/v2.2.1/attempts/118688/review/']);
      expect(question.id, '101');
      expect(question.text, 'प्रश्न');
      expect(question.explanation, 'व्याख्या');
      expect(question.options.single.text, 'उत्तर');
      expect(question.correctOptionIds, ['12']);
      expect(review.selectedAnswers, [12]);
      expect(review.fileUrls, ['https://cdn.testpress.example/$oldFile']);
    },
  );

  test(
    'loads saved files for V3 file questions using the user-answer ID',
    () async {
      final requests = <String>[];
      final source = sourceWith((request) {
        requests.add(request.path);
        if (request.path == answerUrl) return answerDetails([oldFile]);
        return {
          'results': {
            'user_answers': [
              {'id': 9774605, 'exam_question_id': 99976},
            ],
            'exam_questions': [
              {'id': 99976, 'type': 'File Type'},
            ],
          },
        };
      });

      final question = (await source.getQuestions('118688')).single;
      expect(question.id, '9774605');
      expect(question.type, 'fileUpload');
      expect(question.files, [oldFile]);
      expect(requests, [
        '/api/v3/attempts/118688/user_answers/?page_size=1000',
        answerUrl,
      ]);
    },
  );

  test(
    'an attachment lookup can fail without losing the question list',
    () async {
      const otherAnswer = '/api/v2.3/attempts/118688/questions/9774606/';
      var attachmentUnavailable = true;
      var attachmentMalformed = false;
      final source = sourceWith(
        (request) {
          if (request.path == answerUrl) {
            return attachmentMalformed
                ? {
                    'files': [
                      {'url': 'https://cdn.testpress.example/bad.pdf'},
                    ],
                  }
                : answerDetails([oldFile]);
          }
          if (request.path == otherAnswer) return answerDetails([]);
          return {
            'results': {
              'user_answers': [
                {'id': 9774605, 'exam_question_id': 1},
                {'id': 9774606, 'exam_question_id': 2},
                {'id': 9774607, 'exam_question_id': 3},
              ],
              'exam_questions': [
                {'id': 1, 'order': 1, 'type': 'File Type'},
                {'id': 2, 'order': 2, 'type': 'File Type'},
                {'id': 3, 'order': 3, 'type': 'Essay'},
              ],
            },
          };
        },
        shouldFail: (request) =>
            request.path == answerUrl && attachmentUnavailable,
      );

      final questions = await source.getQuestions('118688');
      expect(questions.map((question) => question.id), [
        '9774605',
        '9774606',
        '9774607',
      ]);
      expect(questions[0].files, isNull);
      expect(questions[1].files, isEmpty);
      expect(questions[2].type, 'essay');

      attachmentUnavailable = false;
      attachmentMalformed = true;
      final questionsWithMalformedAttachment = await source.getQuestions(
        '118688',
      );
      expect(questionsWithMalformedAttachment.first.files, isNull);
      expect(questionsWithMalformedAttachment, hasLength(3));

      attachmentMalformed = false;
      expect(await source.getExamFilePaths('118688', '9774605'), [oldFile]);
    },
  );

  test(
    'uploads a multipart file then saves only storage keys on the answer',
    () async {
      final directory = await Directory.systemTemp.createTemp('exam_file_test');
      addTearDown(() => directory.delete(recursive: true));
      final file = await File(
        '${directory.path}/response.pdf',
      ).writeAsString('answer');
      final requests = <RequestOptions>[];
      final source = sourceWith((request) {
        requests.add(request);
        return request.method == 'POST'
            ? {'id': newFile, 'url': 'https://cdn.testpress.example/$newFile'}
            : answerDetails([newFile]);
      });

      final url = await source.uploadFile(file);
      final key = AnswerDto.fileStoragePath(url);
      final answer = AnswerDto(
        questionId: '9774605',
        selectedOptions: const [],
        files: [key],
      );
      await source.submitAnswer('118688', '9774605', answer);

      expect(requests.map((request) => request.method), ['POST', 'PUT']);
      expect(requests.first.path, '/api/v2.3/image_upload/');
      final part = (requests.first.data as FormData).files.single;
      expect(part.key, 'file');
      expect(part.value.filename, 'response.pdf');
      expect(requests.last.path, answerUrl);
      expect(requests.last.data['files'], [newFile]);
      expect(answer.hasAnswer, isTrue);
    },
  );

  test(
    'rejects a successful status that did not save the requested file',
    () async {
      final source = sourceWith((_) => answerDetails([oldFile]));
      final answer = AnswerDto(
        questionId: '9774605',
        selectedOptions: const [],
        files: [newFile],
      );

      await expectLater(
        source.submitAnswer('118688', '9774605', answer),
        throwsStateError,
      );
    },
  );
}
