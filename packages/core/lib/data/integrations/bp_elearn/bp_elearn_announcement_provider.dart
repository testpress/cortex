import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../providers/user_provider.dart';
import 'bp_elearn_announcement_api_service.dart';
import 'bp_elearn_announcement_repository.dart';
import 'models/bp_elearn_announcement_dto.dart';

part 'bp_elearn_announcement_provider.g.dart';

@riverpod
BPElearnAnnouncementApiService bPElearnAnnouncementApiService(
  BPElearnAnnouncementApiServiceRef _,
) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  return BPElearnAnnouncementApiService(dio);
}

@riverpod
BPElearnAnnouncementRepository bPElearnAnnouncementRepository(
  BPElearnAnnouncementRepositoryRef ref,
) {
  return BPElearnAnnouncementRepository(
    ref.watch(bPElearnAnnouncementApiServiceProvider),
  );
}

@riverpod
Future<BPElearnAnnouncementListResponseDto> bPElearnAnnouncements(
  BPElearnAnnouncementsRef ref, {
  int page = 1,
  int length = 10,
  int days = 90,
}) async {
  final user = await ref.watch(userProvider.future);
  final username = user?.username ?? '';
  if (username.isEmpty) {
    return BPElearnAnnouncementListResponseDto(page: page, length: length);
  }

  return ref
      .watch(bPElearnAnnouncementRepositoryProvider)
      .getAnnouncements(
        studentNo: username,
        page: page,
        length: length,
        days: days,
      );
}

@riverpod
Future<BPElearnAnnouncementDetailDto> bPElearnAnnouncementDetail(
  BPElearnAnnouncementDetailRef ref, {
  required String id,
}) async {
  final user = await ref.watch(userProvider.future);
  final username = user?.username ?? '';
  if (username.isEmpty || id.isEmpty) {
    return BPElearnAnnouncementDetailDto(
      id: id,
      subject: '',
      createdAt: '',
      read: false,
      message: '',
    );
  }

  return ref
      .watch(bPElearnAnnouncementRepositoryProvider)
      .getAnnouncementDetail(studentNo: username, id: id);
}
