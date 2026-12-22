import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../exceptions/api_exception.dart';
import '../../providers/user_provider.dart';
import 'bp_elearn_announcement_api_service.dart';
import 'bp_elearn_announcement_repository.dart';
import 'models/bp_elearn_announcement_dto.dart';

part 'bp_elearn_announcement_provider.g.dart';

/// Isolated HTTP client for Brilliant Pala ERP announcement APIs.
///
/// Intentionally separate from the core Testpress `dioProvider` so Testpress
/// JWT headers and `AuthInterceptor` session-expiry handling are never applied
/// to external ERP endpoints (see ADR 0011).
@riverpod
Dio bPElearnAnnouncementDio(BPElearnAnnouncementDioRef _) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
}

@riverpod
BPElearnAnnouncementApiService bPElearnAnnouncementApiService(
  BPElearnAnnouncementApiServiceRef ref,
) {
  return BPElearnAnnouncementApiService(
    ref.watch(bPElearnAnnouncementDioProvider),
  );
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
    throw const ApiException(
      'unauthenticated_student',
      type: ApiErrorType.unauthorized,
      data: {'code': 'unauthenticated_student'},
    );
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
  if (username.isEmpty) {
    throw const ApiException(
      'unauthenticated_student',
      type: ApiErrorType.unauthorized,
      data: {'code': 'unauthenticated_student'},
    );
  }
  if (id.isEmpty) {
    throw const ApiException(
      'missing_announcement_id',
      type: ApiErrorType.badRequest,
      data: {'code': 'missing_announcement_id'},
    );
  }

  return ref
      .watch(bPElearnAnnouncementRepositoryProvider)
      .getAnnouncementDetail(studentNo: username, id: id);
}
