import 'package:flutter/foundation.dart';

/// Backend-controlled seasonal campaign metadata from `/api/v3/festives/app/`.
@immutable
class FestiveCampaignDto {
  const FestiveCampaignDto({this.occasion, this.videoPlayerOverlayUrl});

  /// Occasion key matching backend `occasions.py` (e.g. `christmas`, `new_year`).
  final String? occasion;

  /// Absolute URL of the transparent web overlay page for video players.
  final String? videoPlayerOverlayUrl;

  bool get isActive => occasion != null && occasion!.isNotEmpty;

  /// Validated http/https URL for [videoPlayerOverlayUrl], or `null` if invalid.
  Uri? get validVideoOverlayUri {
    final raw = videoPlayerOverlayUrl;
    if (raw == null || raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        !uri.hasAuthority) {
      return null;
    }
    return uri;
  }

  factory FestiveCampaignDto.fromJson(Map<String, dynamic> json) {
    final rawOccasion = (json['occasion'] as String?)?.trim().toLowerCase();
    final rawUrl = (json['video_player_overlay_url'] as String?)?.trim();
    final occasion = (rawOccasion == null || rawOccasion.isEmpty)
        ? null
        : rawOccasion;
    final overlayUrl = (rawUrl == null || rawUrl.isEmpty) ? null : rawUrl;
    return FestiveCampaignDto(
      occasion: occasion,
      videoPlayerOverlayUrl: overlayUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'occasion': occasion,
    'video_player_overlay_url': videoPlayerOverlayUrl,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FestiveCampaignDto &&
          runtimeType == other.runtimeType &&
          occasion == other.occasion &&
          videoPlayerOverlayUrl == other.videoPlayerOverlayUrl;

  @override
  int get hashCode => Object.hash(occasion, videoPlayerOverlayUrl);
}
