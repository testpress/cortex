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
    Map<String, dynamic> Function(RequestOptions) respond,
  ) {
    final dio = Dio(BaseOptions(baseUrl: 'https://testpress.example'));
    addTearDown(() => dio.close(force: true));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) => handler.resolve(
          Response(
            requestOptions: request,
            statusCode: 200,
            data: respond(request),
          ),
        ),
      ),
    );
    return HttpDataSource(dio: dio);
  }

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
