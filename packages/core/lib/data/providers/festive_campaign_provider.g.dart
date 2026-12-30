// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'festive_campaign_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$festiveCampaignHash() => r'6c41666d9f8105d87798f33f617eee75963d58f2';

/// Manages the active festive campaign fetched from `/api/v3/festives/app/`
/// with offline cache hydration, throttled resume refreshes, and logout cleanup.
///
/// Copied from [FestiveCampaign].
@ProviderFor(FestiveCampaign)
final festiveCampaignProvider =
    NotifierProvider<FestiveCampaign, FestiveCampaignDto?>.internal(
      FestiveCampaign.new,
      name: r'festiveCampaignProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$festiveCampaignHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$FestiveCampaign = Notifier<FestiveCampaignDto?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
