import 'dart:developer' as dev;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network/network_utils.dart';
import '../auth/auth_provider.dart';
import '../models/festive_campaign_dto.dart';
import '../repositories/festive_campaign_repository.dart';

part 'festive_campaign_provider.g.dart';

/// Fetches the active festive campaign for online video playback.
///
/// Returns `null` when unauthenticated, offline, inactive, or on fetch failure
/// so video playback is never interrupted.
@riverpod
Future<FestiveCampaignDto?> festiveCampaign(FestiveCampaignRef ref) async {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  if (!isAuthenticated) return null;
  if (!await hasInternetConnection()) return null;

  try {
    final campaign = await ref
        .read(festiveCampaignRepositoryProvider)
        .getCampaign();
    return campaign.isActive ? campaign : null;
  } catch (error, stackTrace) {
    dev.log(
      'Failed to fetch festive campaign',
      error: error,
      stackTrace: stackTrace,
    );
    return null;
  }
}
