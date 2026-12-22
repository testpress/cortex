import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../exceptions/api_exception.dart';
import '../../providers/user_provider.dart';
import 'bp_elearn_exam_api_service.dart';
import 'bp_elearn_exam_repository.dart';
import 'models/bp_elearn_announcement_dto.dart';
import 'models/bp_elearn_paginated_response_dto.dart';

part 'bp_elearn_provider.g.dart';

@riverpod
BPElearnExamApiService bPElearnExamApiService(BPElearnExamApiServiceRef _) {
  final examDio = Dio();

  if (!kIsWeb) {
    examDio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback = (cert, host, port) =>
            host == '65.108.62.51';
        return client;
      },
    );
  }

  final announcementsDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  return BPElearnExamApiService(examDio, announcementsDio: announcementsDio);
}

@riverpod
BPElearnExamRepository bPElearnExamRepository(BPElearnExamRepositoryRef ref) {
  return BPElearnExamRepository(ref.watch(bPElearnExamApiServiceProvider));
}

@riverpod
Future<BPElearnPaginatedResponseDto> bPElearnModelExamResults(
  BPElearnModelExamResultsRef ref, {
  required int page,
  required int limit,
}) async {
  final user = await ref.watch(userProvider.future);
  final username = user?.username ?? '';

  if (username.isEmpty) {
    return BPElearnPaginatedResponseDto();
  }

  final repository = ref.watch(bPElearnExamRepositoryProvider);
  return repository.getModelExamResults(
    studentNo: username,
    page: page,
    limit: limit,
  );
}

@riverpod
Future<BPElearnPaginatedResponseDto> bPElearnWeeklyExamResults(
  BPElearnWeeklyExamResultsRef ref, {
  required int page,
  required int limit,
}) async {
  final user = await ref.watch(userProvider.future);
  final username = user?.username ?? '';

  if (username.isEmpty) {
    return BPElearnPaginatedResponseDto();
  }

  final repository = ref.watch(bPElearnExamRepositoryProvider);
  return repository.getWeeklyExamResults(
    studentNo: username,
    page: page,
    limit: limit,
  );
}

@riverpod
Future<AnnouncementPage> bPElearnAnnouncements(
  BPElearnAnnouncementsRef ref, {
  int page = 1,
  int length = 10,
  int days = 90,
}) async {
  final username = await _requireStudentNo(ref);
  return ref
      .watch(bPElearnExamRepositoryProvider)
      .getAnnouncements(
        studentNo: username,
        page: page,
        length: length,
        days: days,
      );
}

@riverpod
Future<AnnouncementDetail> bPElearnAnnouncementDetail(
  BPElearnAnnouncementDetailRef ref, {
  required String id,
}) async {
  final username = await _requireStudentNo(ref);
  return ref
      .watch(bPElearnExamRepositoryProvider)
      .getAnnouncementDetail(studentNo: username, id: id);
}

/// Marks a student announcement read and refreshes the announcements list.
@Riverpod(keepAlive: true)
class BPElearnAnnouncementReadAction extends _$BPElearnAnnouncementReadAction {
  @override
  void build() {}

  Future<void> markAsRead(String id) async {
    final username = await _requireStudentNo(ref);
    await ref
        .read(bPElearnExamRepositoryProvider)
        .markAnnouncementRead(studentNo: username, id: id);
    ref.invalidate(bPElearnAnnouncementsProvider);
  }
}

Future<String> _requireStudentNo(Ref ref) async {
  final user = await ref.watch(userProvider.future);
  final username = user?.username ?? '';
  if (username.isEmpty) {
    throw const ApiException(
      'Student account is unavailable.',
      type: ApiErrorType.unauthorized,
    );
  }
  return username;
}
