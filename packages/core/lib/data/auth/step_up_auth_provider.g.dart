// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'step_up_auth_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$stepUpAuthClockHash() => r'f633bc1c5509d33a081fac28dd2d5941c175ac23';

/// See also [stepUpAuthClock].
@ProviderFor(stepUpAuthClock)
final stepUpAuthClockProvider =
    AutoDisposeProvider<DateTime Function()>.internal(
      stepUpAuthClock,
      name: r'stepUpAuthClockProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$stepUpAuthClockHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StepUpAuthClockRef = AutoDisposeProviderRef<DateTime Function()>;
String _$stepUpAuthHash() => r'1c484be9de41ebae7a183c6f283254ecb00da7d4';

/// Tracks whether the signed-in user has recently confirmed their password
/// for protected actions (such as opening the Discussion Forum).
///
/// Copied from [StepUpAuth].
@ProviderFor(StepUpAuth)
final stepUpAuthProvider = NotifierProvider<StepUpAuth, DateTime?>.internal(
  StepUpAuth.new,
  name: r'stepUpAuthProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$stepUpAuthHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$StepUpAuth = Notifier<DateTime?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
