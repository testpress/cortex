import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/screens/app_settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeIapClient implements AppleIapClient {
  final StreamController<List<PurchaseDetails>> controller =
      StreamController<List<PurchaseDetails>>.broadcast();
  bool emitRestoredOnRestore = false;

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
  Future<void> completePurchase(PurchaseDetails purchase) async {}

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    if (emitRestoredOnRestore) {
      controller.add([
        PurchaseDetails(
          productID: 'com.test.course1',
          verificationData: PurchaseVerificationData(
            localVerificationData: 'jws-restore',
            serverVerificationData: 'jws-restore',
            source: 'app_store',
          ),
          transactionDate: '2026-12-13T10:00:00Z',
          status: PurchaseStatus.restored,
        )..pendingCompletePurchase = true,
      ]);
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Widget> buildSubject({
    required SharedPreferences prefs,
    required bool isIos,
    required bool appleIapEnabled,
    _FakeIapClient? iapClient,
  }) async {
    final client = iapClient ?? _FakeIapClient();
    return ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        dataSourceProvider.overrideWithValue(const MockDataSource()),
        appleIapSupportedProvider.overrideWithValue(isIos),
        instituteSettingsProvider.overrideWith(
          (ref) => InstituteSettings.fromJson({
            'apple_iap_enabled': appleIapEnabled,
          }),
        ),
        appleIapRecoveryControllerProvider.overrideWith(
          (ref) => AppleIapRecoveryController(
            iapService: AppleIapService(client: client),
            dataSource: const MockDataSource(),
            restoreTimeout: const Duration(milliseconds: 20),
          ),
        ),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: WidgetsApp(
          color: const Color(0xFFFFFFFF),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          pageRouteBuilder:
              <T>(RouteSettings settings, WidgetBuilder builder) =>
                  PageRouteBuilder<T>(
                    settings: settings,
                    pageBuilder: (context, _, _) => builder(context),
                  ),
          home: AppSettingsScreen(onBack: () {}),
        ),
      ),
    );
  }

  group('AppSettingsScreen Restore Purchases', () {
    testWidgets('hides Restore Purchases on Android or when IAP is disabled', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        await buildSubject(prefs: prefs, isIos: false, appleIapEnabled: true),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Restore Purchases'), findsNothing);

      await tester.pumpWidget(
        await buildSubject(prefs: prefs, isIos: true, appleIapEnabled: false),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Restore Purchases'), findsNothing);
    });

    testWidgets(
      'shows Restore Purchases on iOS when IAP is enabled and handles empty/success restore',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final client = _FakeIapClient();
        addTearDown(client.controller.close);

        await tester.pumpWidget(
          await buildSubject(
            prefs: prefs,
            isIos: true,
            appleIapEnabled: true,
            iapClient: client,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final restoreFinder = find.text('Restore Purchases');
        expect(restoreFinder, findsOneWidget);

        final restoreSemanticsFinder = find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              (w.properties.button ?? false) &&
              w.properties.label == 'Restore Purchases',
        );
        expect(restoreSemanticsFinder, findsOneWidget);
        expect(
          tester.getSize(restoreSemanticsFinder).height,
          greaterThanOrEqualTo(48.0),
        );

        await tester.ensureVisible(restoreFinder);
        await tester.tap(restoreFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('No recoverable purchases found.'), findsOneWidget);

        client.emitRestoredOnRestore = true;
        await tester.tap(restoreFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Purchases restored successfully.'), findsOneWidget);
      },
    );
  });
}
