import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/exceptions/api_exception.dart';
import '../data/models/store_models.dart';
import '../data/sources/data_source.dart';
import '../data/sources/data_source_provider.dart';
import 'apple_iap_service.dart';

enum AppleIapRecoveryStatus { idle, restoring, success, empty, error }

class AppleIapRecoveryState {
  final AppleIapRecoveryStatus status;
  final String? message;
  final int restoredEpoch;
  final AppleIapRestoreResultDto? lastResult;

  const AppleIapRecoveryState({
    this.status = AppleIapRecoveryStatus.idle,
    this.message,
    this.restoredEpoch = 0,
    this.lastResult,
  });

  AppleIapRecoveryState copyWith({
    AppleIapRecoveryStatus? status,
    String? message,
    bool clearMessage = false,
    int? restoredEpoch,
    AppleIapRestoreResultDto? lastResult,
  }) {
    return AppleIapRecoveryState(
      status: status ?? this.status,
      message: clearMessage ? null : (message ?? this.message),
      restoredEpoch: restoredEpoch ?? this.restoredEpoch,
      lastResult: lastResult ?? this.lastResult,
    );
  }
}

/// Coordinates app-startup unfinished StoreKit transaction recovery and
/// user-initiated Restore Purchases from Settings.
class AppleIapRecoveryController extends StateNotifier<AppleIapRecoveryState> {
  AppleIapRecoveryController({
    required AppleIapService iapService,
    required DataSource dataSource,
    Duration restoreTimeout = const Duration(seconds: 3),
  }) : _iapService = iapService,
       _dataSource = dataSource,
       _restoreTimeout = restoreTimeout,
       super(const AppleIapRecoveryState());

  final AppleIapService _iapService;
  final DataSource _dataSource;
  final Duration _restoreTimeout;

  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  final Set<String> _activeInteractiveProductIds = {};
  Completer<void>? _pendingRestoreCompleter;
  bool _isProcessingBatch = false;

  /// Marks [appleProductId] as currently owned by an interactive purchase flow
  /// so startup recovery does not double-process it.
  void markInteractivePurchaseActive(String appleProductId) {
    _activeInteractiveProductIds.add(appleProductId);
  }

  /// Releases [appleProductId] after the interactive purchase flow finishes.
  void clearInteractivePurchaseActive(String appleProductId) {
    _activeInteractiveProductIds.remove(appleProductId);
  }

  /// Starts listening to StoreKit's `purchaseStream` for unfinished or restored
  /// transactions. Safe to call multiple times.
  void startListening() {
    _purchaseSubscription ??= _iapService.purchaseStream.listen(
      _onPurchaseUpdates,
    );
  }

  /// Triggers StoreKit `restorePurchases` and submits returned transactions to
  /// the backend recovery endpoint.
  Future<void> restorePurchases({String? applicationUserName}) async {
    if (state.status == AppleIapRecoveryStatus.restoring) return;

    startListening();
    state = state.copyWith(
      status: AppleIapRecoveryStatus.restoring,
      clearMessage: true,
    );

    final completer = Completer<void>();
    _pendingRestoreCompleter = completer;

    try {
      await _iapService.restorePurchases(
        applicationUserName: applicationUserName,
      );
      await completer.future.timeout(_restoreTimeout, onTimeout: () {});
      if (!mounted) return;
      if (state.status == AppleIapRecoveryStatus.restoring) {
        state = state.copyWith(
          status: AppleIapRecoveryStatus.empty,
          message: 'No recoverable purchases found.',
        );
      }
    } catch (e, st) {
      dev.log(
        'Restore purchases failed',
        name: 'AppleIAPRecovery',
        error: e,
        stackTrace: st,
      );
      if (!mounted) return;
      state = state.copyWith(
        status: AppleIapRecoveryStatus.error,
        message: _friendlyErrorMessage(
          e,
          fallback: 'Could not restore purchases. Please try again.',
        ),
      );
    } finally {
      if (identical(_pendingRestoreCompleter, completer)) {
        _pendingRestoreCompleter = null;
      }
    }
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    if (_isProcessingBatch) return;
    final isManualRestore = _pendingRestoreCompleter != null;

    final eligible = purchases.where((purchase) {
      final isRecoverableStatus =
          purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored;
      if (!isRecoverableStatus) return false;
      if (!isManualRestore &&
          _activeInteractiveProductIds.contains(purchase.productID)) {
        return false;
      }
      return purchase.verificationData.serverVerificationData.trim().isNotEmpty;
    }).toList();

    if (eligible.isEmpty) {
      if (isManualRestore &&
          purchases.any((p) => p.status == PurchaseStatus.error)) {
        final errorPurchase = purchases.firstWhere(
          (p) => p.status == PurchaseStatus.error,
        );
        if (errorPurchase.pendingCompletePurchase) {
          await _iapService.completePurchase(errorPurchase);
        }
        if (mounted) {
          state = state.copyWith(
            status: AppleIapRecoveryStatus.error,
            message:
                errorPurchase.error?.message ??
                'Could not restore purchases. Please try again.',
          );
        }
        _completePendingRestore();
      }
      return;
    }

    _isProcessingBatch = true;
    try {
      final result = await _dataSource.restoreAppleIap(
        signedTransactions: [
          for (final p in eligible) p.verificationData.serverVerificationData,
        ],
      );

      for (final purchase in eligible) {
        if (purchase.pendingCompletePurchase) {
          await _iapService.completePurchase(purchase);
        }
      }

      if (!mounted) return;
      final hasRecovered = result.hasRestored || result.hasAlreadyActive;
      state = state.copyWith(
        status: hasRecovered
            ? AppleIapRecoveryStatus.success
            : (result.rejectedCount > 0 && result.expiredCount == 0
                  ? AppleIapRecoveryStatus.error
                  : AppleIapRecoveryStatus.empty),
        message: _formatResultMessage(result),
        restoredEpoch: result.hasRestored
            ? state.restoredEpoch + 1
            : state.restoredEpoch,
        lastResult: result,
      );
    } catch (e, st) {
      dev.log(
        'Apple IAP recovery failed',
        name: 'AppleIAPRecovery',
        error: e,
        stackTrace: st,
      );
      final errStr = e.toString();
      if (errStr.contains('does not belong to this student account')) {
        for (final purchase in eligible) {
          if (purchase.pendingCompletePurchase) {
            await _iapService.completePurchase(purchase);
          }
        }
      }
      if (!mounted) return;
      state = state.copyWith(
        status: AppleIapRecoveryStatus.error,
        message: errStr.contains('does not belong to this student account')
            ? 'This Apple purchase belongs to another Testpress account.'
            : _friendlyErrorMessage(
                e,
                fallback:
                    'Could not verify restored purchases. Please try again.',
              ),
      );
    } finally {
      _isProcessingBatch = false;
      _completePendingRestore();
    }
  }

  void _completePendingRestore() {
    final completer = _pendingRestoreCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  String _formatResultMessage(AppleIapRestoreResultDto result) {
    final serverMessage = result.message?.trim();
    if (serverMessage != null && serverMessage.isNotEmpty) {
      return serverMessage;
    }
    if (result.restoredCount > 0) {
      return 'Purchases restored successfully.';
    }
    if (result.alreadyActiveCount > 0) {
      return 'Your purchases are already available.';
    }
    if (result.expiredCount > 0) {
      return 'Previous subscription has expired and cannot be restored.';
    }
    if (result.rejectedCount > 0) {
      return 'This Apple purchase belongs to another Testpress account.';
    }
    return 'No recoverable purchases found.';
  }

  String _friendlyErrorMessage(Object error, {required String fallback}) {
    if (error is ApiException && error.message.trim().isNotEmpty) {
      return error.message;
    }
    return fallback;
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }
}

final appleIapRecoveryControllerProvider =
    StateNotifierProvider<AppleIapRecoveryController, AppleIapRecoveryState>(
      (ref) => AppleIapRecoveryController(
        iapService: ref.watch(appleIapServiceProvider),
        dataSource: ref.watch(dataSourceProvider),
      ),
    );
