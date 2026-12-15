import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:core/generated/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAppleIapClient implements AppleIapClient {
  final StreamController<List<PurchaseDetails>> controller =
      StreamController<List<PurchaseDetails>>.broadcast();
  final List<PurchaseDetails> completedPurchases = [];
  int restoreCalls = 0;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => controller.stream;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    return ProductDetailsResponse(productDetails: [], notFoundIDs: []);
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async =>
      true;

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completedPurchases.add(purchase);
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restoreCalls++;
  }
}

class _FakeRestoreDataSource extends MockDataSource {
  AppleIapRestoreResultDto nextResult = const AppleIapRestoreResultDto(
    restoredCount: 1,
    message: 'Purchases restored successfully.',
  );
  Object? nextError;
  Duration? delay;
  List<List<String>> receivedBatches = [];

  @override
  Future<AppleIapRestoreResultDto> restoreAppleIap({
    required List<String> signedTransactions,
  }) async {
    receivedBatches.add(signedTransactions);
    if (delay != null) {
      await Future<void>.delayed(delay!);
    }
    if (nextError != null) throw nextError!;
    return nextResult;
  }
}

PurchaseDetails _makePurchase({
  String id = 'com.test.course1',
  PurchaseStatus status = PurchaseStatus.purchased,
  String jws = 'signed-jws-token',
  bool pendingComplete = true,
}) {
  return PurchaseDetails(
    productID: id,
    verificationData: PurchaseVerificationData(
      localVerificationData: jws,
      serverVerificationData: jws,
      source: 'app_store',
    ),
    transactionDate: '2026-12-13T10:00:00Z',
    status: status,
  )..pendingCompletePurchase = pendingComplete;
}

void main() {
  group('AppleIapRecoveryController', () {
    test(
      'recovers unfinished transaction on startup and completes it',
      () async {
        final client = _FakeAppleIapClient();
        final dataSource = _FakeRestoreDataSource();
        final controller = AppleIapRecoveryController(
          iapService: AppleIapService(client: client),
          dataSource: dataSource,
          restoreTimeout: const Duration(milliseconds: 50),
        );
        addTearDown(() async {
          controller.dispose();
          await client.controller.close();
        });

        controller.startListening();
        client.controller.add([_makePurchase(jws: 'jws-startup-1')]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(dataSource.receivedBatches, [
          ['jws-startup-1'],
        ]);
        expect(client.completedPurchases, hasLength(1));
        expect(controller.state.status, AppleIapRecoveryStatus.success);
        expect(controller.state.restoredEpoch, 1);
      },
    );

    test('skips transactions owned by active interactive purchase', () async {
      final client = _FakeAppleIapClient();
      final dataSource = _FakeRestoreDataSource();
      final controller = AppleIapRecoveryController(
        iapService: AppleIapService(client: client),
        dataSource: dataSource,
        restoreTimeout: const Duration(milliseconds: 50),
      );
      addTearDown(() async {
        controller.dispose();
        await client.controller.close();
      });

      controller.startListening();
      controller.markInteractivePurchaseActive('com.test.active');
      client.controller.add([_makePurchase(id: 'com.test.active')]);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(dataSource.receivedBatches, isEmpty);
      expect(client.completedPurchases, isEmpty);

      controller.clearInteractivePurchaseActive('com.test.active');
    });

    test(
      'completes foreign-account transaction without granting access',
      () async {
        final client = _FakeAppleIapClient();
        final dataSource = _FakeRestoreDataSource()
          ..nextResult = const AppleIapRestoreResultDto(
            restoredCount: 0,
            rejectedCount: 1,
            hasConflict: true,
          );
        final controller = AppleIapRecoveryController(
          iapService: AppleIapService(client: client),
          dataSource: dataSource,
          restoreTimeout: const Duration(milliseconds: 50),
        );
        addTearDown(() async {
          controller.dispose();
          await client.controller.close();
        });

        controller.startListening();
        client.controller.add([_makePurchase(jws: 'jws-foreign')]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(client.completedPurchases, hasLength(1));
        expect(controller.state.status, AppleIapRecoveryStatus.error);
        expect(
          controller.state.messageCode,
          AppleIapRecoveryMessageCode.wrongAccount,
        );
        expect(controller.state.restoredEpoch, 0);
      },
    );

    test(
      'does not completePurchase on transient verification failure',
      () async {
        final client = _FakeAppleIapClient();
        final dataSource = _FakeRestoreDataSource()
          ..nextError = const ApiException(
            'Network error',
            type: ApiErrorType.serverError,
          );
        final controller = AppleIapRecoveryController(
          iapService: AppleIapService(client: client),
          dataSource: dataSource,
          restoreTimeout: const Duration(milliseconds: 50),
        );
        addTearDown(() async {
          controller.dispose();
          await client.controller.close();
        });

        controller.startListening();
        client.controller.add([_makePurchase(jws: 'jws-transient')]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(client.completedPurchases, isEmpty);
        expect(controller.state.status, AppleIapRecoveryStatus.error);
        expect(controller.state.message, 'Network error');
        expect(controller.state.restoredEpoch, 0);
      },
    );

    test(
      'handles expired subscription without incrementing restoredEpoch',
      () async {
        final client = _FakeAppleIapClient();
        final dataSource = _FakeRestoreDataSource()
          ..nextResult = const AppleIapRestoreResultDto(
            restoredCount: 0,
            expiredCount: 1,
          );
        final controller = AppleIapRecoveryController(
          iapService: AppleIapService(client: client),
          dataSource: dataSource,
          restoreTimeout: const Duration(milliseconds: 50),
        );
        addTearDown(() async {
          controller.dispose();
          await client.controller.close();
        });

        controller.startListening();
        client.controller.add([
          _makePurchase(status: PurchaseStatus.restored, jws: 'jws-expired'),
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(client.completedPurchases, hasLength(1));
        expect(controller.state.status, AppleIapRecoveryStatus.empty);
        expect(controller.state.restoredEpoch, 0);
        expect(
          controller.state.messageCode,
          AppleIapRecoveryMessageCode.expired,
        );
        expect(
          controller.state.resolveMessage(AppLocalizationsEn()),
          contains('expired'),
        );
      },
    );

    test(
      'manual restore times out cleanly when no purchases are returned',
      () async {
        final client = _FakeAppleIapClient();
        final dataSource = _FakeRestoreDataSource();
        final controller = AppleIapRecoveryController(
          iapService: AppleIapService(client: client),
          dataSource: dataSource,
          restoreTimeout: const Duration(milliseconds: 30),
        );
        addTearDown(() async {
          controller.dispose();
          await client.controller.close();
        });

        await controller.restorePurchases();

        expect(client.restoreCalls, 1);
        expect(controller.state.status, AppleIapRecoveryStatus.empty);
        expect(controller.state.messageCode, AppleIapRecoveryMessageCode.empty);
        expect(
          controller.state.resolveMessage(AppLocalizationsEn()),
          'No recoverable purchases found.',
        );
      },
    );

    test(
      'AppleIapRestoreResultDto.fromJson parses backend restore response keys',
      () {
        final dto = AppleIapRestoreResultDto.fromJson({
          'recovered_count': 2,
          'already_available_count': 1,
          'expired_count': 0,
          'failed_count': 2,
          'results': [
            {'status': 'conflict'},
            {'status': 'invalid'},
          ],
        });

        expect(dto.restoredCount, 2);
        expect(dto.alreadyActiveCount, 1);
        expect(dto.expiredCount, 0);
        expect(dto.rejectedCount, 2);
        expect(dto.hasConflict, isTrue);
        expect(dto.hasRestored, isTrue);
        expect(dto.hasAlreadyActive, isTrue);

        final invalidOnly = AppleIapRestoreResultDto.fromJson({
          'failed_count': 1,
          'results': [
            {'status': 'invalid'},
          ],
        });
        expect(invalidOnly.rejectedCount, 1);
        expect(invalidOnly.hasConflict, isFalse);
      },
    );

    test(
      'uses neutral verifyFailed message for non-conflict rejected transactions',
      () async {
        final client = _FakeAppleIapClient();
        final dataSource = _FakeRestoreDataSource()
          ..nextResult = const AppleIapRestoreResultDto(
            restoredCount: 0,
            rejectedCount: 1,
            hasConflict: false,
          );
        final controller = AppleIapRecoveryController(
          iapService: AppleIapService(client: client),
          dataSource: dataSource,
          restoreTimeout: const Duration(milliseconds: 50),
        );
        addTearDown(() async {
          controller.dispose();
          await client.controller.close();
        });

        controller.startListening();
        client.controller.add([_makePurchase(jws: 'jws-invalid')]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(client.completedPurchases, hasLength(1));
        expect(controller.state.status, AppleIapRecoveryStatus.error);
        expect(
          controller.state.messageCode,
          AppleIapRecoveryMessageCode.verifyFailed,
        );
      },
    );

    test(
      'manual restore awaits slow backend verification beyond restoreTimeout',
      () async {
        final client = _FakeAppleIapClient();
        final dataSource = _FakeRestoreDataSource()
          ..delay = const Duration(milliseconds: 80);
        final controller = AppleIapRecoveryController(
          iapService: AppleIapService(client: client),
          dataSource: dataSource,
          restoreTimeout: const Duration(milliseconds: 20),
        );
        addTearDown(() async {
          controller.dispose();
          await client.controller.close();
        });

        final restoreFuture = controller.restorePurchases();
        await Future<void>.delayed(const Duration(milliseconds: 5));
        client.controller.add([
          _makePurchase(status: PurchaseStatus.restored, jws: 'jws-slow'),
        ]);
        await restoreFuture;

        expect(client.completedPurchases, hasLength(1));
        expect(controller.state.status, AppleIapRecoveryStatus.success);
        expect(controller.state.restoredEpoch, 1);
      },
    );

    test(
      'queues concurrent purchaseStream batches instead of dropping them',
      () async {
        final client = _FakeAppleIapClient();
        final dataSource = _FakeRestoreDataSource()
          ..delay = const Duration(milliseconds: 40);
        final controller = AppleIapRecoveryController(
          iapService: AppleIapService(client: client),
          dataSource: dataSource,
          restoreTimeout: const Duration(milliseconds: 50),
        );
        addTearDown(() async {
          controller.dispose();
          await client.controller.close();
        });

        controller.startListening();
        client.controller.add([_makePurchase(jws: 'jws-batch-1')]);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        client.controller.add([_makePurchase(jws: 'jws-batch-2')]);
        await Future<void>.delayed(const Duration(milliseconds: 120));

        expect(dataSource.receivedBatches, [
          ['jws-batch-1'],
          ['jws-batch-2'],
        ]);
        expect(client.completedPurchases, hasLength(2));
        expect(controller.state.restoredEpoch, 2);
      },
    );

    test(
      'resolveMessage prefers localized messageCode over raw server message',
      () {
        final l10n = AppLocalizationsEn();
        const withCode = AppleIapRecoveryState(
          status: AppleIapRecoveryStatus.success,
          message: 'Raw server text',
          messageCode: AppleIapRecoveryMessageCode.success,
        );
        expect(withCode.resolveMessage(l10n), l10n.appleIapRestoreSuccess);

        const withoutCode = AppleIapRecoveryState(
          status: AppleIapRecoveryStatus.error,
          message: 'Fallback server error',
        );
        expect(withoutCode.resolveMessage(l10n), 'Fallback server error');
      },
    );
  });
}
