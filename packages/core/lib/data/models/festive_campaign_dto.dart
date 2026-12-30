import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

/// Backend-controlled seasonal campaign metadata from `/api/v3/festives/app/`.
@immutable
class FestiveCampaignDto {
  const FestiveCampaignDto({this.occasion, this.videoPlayerOverlayUrl});

  /// Occasion key matching backend `occasions.py` (e.g. `christmas`, `new_year`).
  final String? occasion;

  /// Absolute URL of the transparent web overlay page for video players.
  final String? videoPlayerOverlayUrl;

  bool get isActive => occasion != null && occasion!.isNotEmpty;

  /// Validated overlay URI checked against configured app hosts when present.
  Uri? get validVideoOverlayUri => validVideoOverlayUriFor(
    apiBaseUrl: AppConfig.apiBaseUrl,
    whiteLabeledHost: AppConfig.whiteLabeledHost,
    deepLinkHost: AppConfig.deepLinkHost,
  );

  /// Validated http/https URI restricted to hosts configured via [apiBaseUrl],
  /// [whiteLabeledHost], and [deepLinkHost].
  ///
  /// Fails closed by returning `null` when no allowed hosts are configured.
  Uri? validVideoOverlayUriFor({
    String apiBaseUrl = '',
    String whiteLabeledHost = '',
    String deepLinkHost = '',
  }) {
    final raw = videoPlayerOverlayUrl;
    if (raw == null || raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        !uri.hasAuthority) {
      return null;
    }

    final allowedHosts = <String>{
      if (apiBaseUrl.isNotEmpty)
        if (Uri.tryParse(apiBaseUrl)?.host.toLowerCase() case final host?
            when host.isNotEmpty)
          host,
      if (whiteLabeledHost.trim().isNotEmpty)
        whiteLabeledHost.trim().toLowerCase(),
      if (deepLinkHost.trim().isNotEmpty) deepLinkHost.trim().toLowerCase(),
    };

    if (allowedHosts.isEmpty ||
        !allowedHosts.contains(uri.host.toLowerCase())) {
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
