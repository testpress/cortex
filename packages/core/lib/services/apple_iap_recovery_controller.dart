import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/exceptions/api_exception.dart';
import '../data/models/store_models.dart';
import '../data/sources/data_source.dart';
import '../data/sources/data_source_provider.dart';
import '../generated/l10n/app_localizations.dart';
import 'apple_iap_service.dart';

enum AppleIapRecoveryStatus { idle, restoring, success, empty, error }

enum AppleIapRecoveryMessageCode {
  success,
  alreadyAvailable,
  expired,
  wrongAccount,
  empty,
  restoreFailed,
  verifyFailed,
}

class AppleIapRecoveryState {
  final AppleIapRecoveryStatus status;
  final String? message;
  final AppleIapRecoveryMessageCode? messageCode;
  final int restoredEpoch;
  final AppleIapRestoreResultDto? lastResult;

  const AppleIapRecoveryState({
    this.status = AppleIapRecoveryStatus.idle,
    this.message,
    this.messageCode,
    this.restoredEpoch = 0,
    this.lastResult,
  });

  AppleIapRecoveryState copyWith({
    AppleIapRecoveryStatus? status,
    String? message,
    AppleIapRecoveryMessageCode? messageCode,
    bool clearMessage = false,
    int? restoredEpoch,
    AppleIapRestoreResultDto? lastResult,
  }) {
    return AppleIapRecoveryState(
      status: status ?? this.status,
      message: message ?? (clearMessage ? null : this.message),
      messageCode: messageCode ?? (clearMessage ? null : this.messageCode),
      restoredEpoch: restoredEpoch ?? this.restoredEpoch,
      lastResult: lastResult ?? this.lastResult,
    );
  }

  /// Resolves the localized display message for the current recovery state.
  String? resolveMessage(AppLocalizations l10n) {
    final raw = message?.trim();
    if (raw != null && raw.isNotEmpty) {
      return raw;
    }
    return switch (messageCode) {
      AppleIapRecoveryMessageCode.success => l10n.appleIapRestoreSuccess,
      AppleIapRecoveryMessageCode.alreadyAvailable =>
        l10n.appleIapRestoreAlreadyAvailable,
      AppleIapRecoveryMessageCode.expired => l10n.appleIapRestoreExpired,
      AppleIapRecoveryMessageCode.wrongAccount =>
        l10n.appleIapRestoreWrongAccount,
      AppleIapRecoveryMessageCode.empty => l10n.appleIapRestoreEmpty,
      AppleIapRecoveryMessageCode.restoreFailed => l10n.appleIapRestoreFailed,
      AppleIapRecoveryMessageCode.verifyFailed =>
        l10n.appleIapRestoreVerifyFailed,
      null => null,
    };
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
      if (kDebugMode) {
        debugPrint('[AppleIAPRecovery] Calling StoreKit restorePurchases()...');
      }
      await _iapService.restorePurchases(
        applicationUserName: applicationUserName,
      );
      await completer.future.timeout(_restoreTimeout, onTimeout: () {});
      if (!mounted) return;
      if (state.status == AppleIapRecoveryStatus.restoring) {
        if (kDebugMode) {
          debugPrint(
            '[AppleIAPRecovery] StoreKit returned no recoverable transactions.',
          );
        }
        state = state.copyWith(
          status: AppleIapRecoveryStatus.empty,
          clearMessage: true,
          messageCode: AppleIapRecoveryMessageCode.empty,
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
        clearMessage: true,
        message: _dynamicApiErrorMessage(e),
        messageCode: AppleIapRecoveryMessageCode.restoreFailed,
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

    if (kDebugMode) {
      final summary = purchases
          .map((p) => '${p.productID}:${p.status.name}')
          .join(', ');
      debugPrint(
        '[AppleIAPRecovery] StoreKit purchaseStream emitted ${purchases.length} update(s): [$summary] (manualRestore=$isManualRestore, eligible=${eligible.length})',
      );
    }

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
            clearMessage: true,
            message: errorPurchase.error?.message,
            messageCode: AppleIapRecoveryMessageCode.restoreFailed,
          );
        }
        _completePendingRestore();
      }
      return;
    }

    _isProcessingBatch = true;
    try {
      if (kDebugMode) {
        debugPrint(
          '[AppleIAPRecovery] Submitting ${eligible.length} transaction(s) to restoreAppleIap...',
        );
      }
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
        clearMessage: true,
        message: _trimmedServerMessage(result),
        messageCode: _resolveResultMessageCode(result),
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
      final isWrongAccount = errStr.contains(
        'does not belong to this student account',
      );
      state = state.copyWith(
        status: AppleIapRecoveryStatus.error,
        clearMessage: true,
        message: isWrongAccount ? null : _dynamicApiErrorMessage(e),
        messageCode: isWrongAccount
            ? AppleIapRecoveryMessageCode.wrongAccount
            : AppleIapRecoveryMessageCode.verifyFailed,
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

  String? _trimmedServerMessage(AppleIapRestoreResultDto result) {
    final serverMessage = result.message?.trim();
    if (serverMessage != null && serverMessage.isNotEmpty) {
      return serverMessage;
    }
    return null;
  }

  AppleIapRecoveryMessageCode _resolveResultMessageCode(
    AppleIapRestoreResultDto result,
  ) {
    if (result.restoredCount > 0) {
      return AppleIapRecoveryMessageCode.success;
    }
    if (result.alreadyActiveCount > 0) {
      return AppleIapRecoveryMessageCode.alreadyAvailable;
    }
    if (result.expiredCount > 0) {
      return AppleIapRecoveryMessageCode.expired;
    }
    if (result.rejectedCount > 0) {
      return AppleIapRecoveryMessageCode.wrongAccount;
    }
    return AppleIapRecoveryMessageCode.empty;
  }

  String? _dynamicApiErrorMessage(Object error) {
    if (error is ApiException && error.message.trim().isNotEmpty) {
      return error.message;
    }
    return null;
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
