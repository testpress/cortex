// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'festive_campaign_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$festiveCampaignHash() => r'0085a9ea12a67a61d8e600c3768f8e29ea883fb6';

/// Fetches the active festive campaign for online video playback.
///
/// Returns `null` when unauthenticated, offline, inactive, or on fetch failure
/// so video playback is never interrupted.
///
/// Copied from [festiveCampaign].
@ProviderFor(festiveCampaign)
final festiveCampaignProvider =
    AutoDisposeFutureProvider<FestiveCampaignDto?>.internal(
      festiveCampaign,
      name: r'festiveCampaignProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$festiveCampaignHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FestiveCampaignRef = AutoDisposeFutureProviderRef<FestiveCampaignDto?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
