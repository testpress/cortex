import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:core/payment/payu_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePaymentHandler implements PaymentHandler {
  OrderDto? receivedOrder;

  @override
  Future<void> startPayment({
    required OrderDto order,
    required Function(String status, String? message) onResult,
  }) async {
    receivedOrder = order;
    onResult('Cancelled', 'Cancelled');
  }

  @override
  void dispose() {}
}

class _FakeDataSource extends MockDataSource {}

void main() {
  group('OrderDto is_test_payment parsing', () {
    test('parses true, false, null, and absent safely', () {
      final sandboxOrder = OrderDto.fromJson({
        'id': 1,
        'status': 'Confirmed',
        'amount': '100.00',
        'is_test_payment': true,
      });
      final liveOrder = OrderDto.fromJson({
        'id': 2,
        'status': 'Confirmed',
        'amount': '100.00',
        'is_test_payment': false,
      });
      final nullOrder = OrderDto.fromJson({
        'id': 3,
        'status': 'Confirmed',
        'amount': '100.00',
        'is_test_payment': null,
      });
      final legacyOrder = OrderDto.fromJson({
        'id': 4,
        'status': 'Confirmed',
        'amount': '100.00',
      });

      expect(sandboxOrder.isTestPayment, isTrue);
      expect(sandboxOrder.toJson()['is_test_payment'], isTrue);
      expect(liveOrder.isTestPayment, isFalse);
      expect(nullOrder.isTestPayment, isFalse);
      expect(legacyOrder.isTestPayment, isFalse);
    });
  });

  group('PayUHandler.resolveEnvironment', () {
    test('prefers isTestPayment and falls back to pgUrl', () {
      const explicitSandbox = OrderDto(
        id: 1,
        status: 'Confirmed',
        total: '100.00',
        subtotal: '100.00',
        pgUrl: 'https://secure.payu.in/_payment',
        isTestPayment: true,
      );
      const legacySandboxUrl = OrderDto(
        id: 2,
        status: 'Confirmed',
        total: '100.00',
        subtotal: '100.00',
        pgUrl: 'https://test.payu.in/_payment',
      );
      const liveOrder = OrderDto(
        id: 3,
        status: 'Confirmed',
        total: '100.00',
        subtotal: '100.00',
        pgUrl: 'https://secure.payu.in/_payment',
      );

      expect(PayUHandler.resolveEnvironment(explicitSandbox), '1');
      expect(PayUHandler.resolveEnvironment(legacySandboxUrl), '1');
      expect(PayUHandler.resolveEnvironment(liveOrder), '0');
    });
  });

  group('PaymentGatewayFactory routing', () {
    test('prefers backend order gateway hints over institute settings', () {
      final payuSettings = InstituteSettings.fromJson({
        'current_payment_app': 'PayUbiz',
      });

      const razorpayByKey = OrderDto(
        id: 1,
        status: 'Confirmed',
        total: '100.00',
        subtotal: '100.00',
        apiKey: 'rzp_test_12345',
        orderId: 'order_abc123',
        isTestPayment: true,
      );
      const payuByUrl = OrderDto(
        id: 2,
        status: 'Confirmed',
        total: '100.00',
        subtotal: '100.00',
        pgUrl: 'https://test.payu.in/_payment',
        isTestPayment: true,
      );
      const stripeByUrl = OrderDto(
        id: 3,
        status: 'Confirmed',
        total: '100.00',
        subtotal: '100.00',
        pgUrl: 'https://checkout.stripe.com/c/pay/cs_test_123',
      );
      const noHintOrder = OrderDto(
        id: 4,
        status: 'Confirmed',
        total: '100.00',
        subtotal: '100.00',
      );

      expect(
        PaymentGatewayFactory.resolveGateway(
          razorpayByKey,
          settings: payuSettings,
        ),
        'razorpay',
      );
      expect(
        PaymentGatewayFactory.resolveGateway(payuByUrl, settings: null),
        'payubiz',
      );
      expect(
        PaymentGatewayFactory.resolveGateway(
          stripeByUrl,
          settings: payuSettings,
        ),
        'stripe',
      );
      expect(
        PaymentGatewayFactory.resolveGateway(
          noHintOrder,
          settings: payuSettings,
        ),
        'payubiz',
      );
    });

    test(
      'startPayment dispatches resolved handler and blocks unsupported sandbox gateway',
      () async {
        final selectedGateways = <String>[];
        final fakeHandler = _FakePaymentHandler();
        final factory = PaymentGatewayFactory(
          dataSource: _FakeDataSource(),
          handlerBuilder: (gateway) {
            selectedGateways.add(gateway);
            return fakeHandler;
          },
        );

        const razorpaySandboxOrder = OrderDto(
          id: 10,
          status: 'Confirmed',
          total: '100.00',
          subtotal: '100.00',
          apiKey: 'rzp_test_abc',
          orderId: 'order_xyz',
          isTestPayment: true,
        );

        await factory.startPayment(razorpaySandboxOrder);
        expect(selectedGateways, ['razorpay']);
        expect(fakeHandler.receivedOrder?.id, 10);

        final unsupportedSettings = InstituteSettings.fromJson({
          'current_payment_app': 'CCavenue',
        });
        const noHintSandboxOrder = OrderDto(
          id: 11,
          status: 'Confirmed',
          total: '100.00',
          subtotal: '100.00',
          isTestPayment: true,
        );

        final result = await factory.startPayment(
          noHintSandboxOrder,
          settings: unsupportedSettings,
        );
        expect(result.status, PaymentResultStatus.failed);
        expect(
          result.message,
          'Sandbox payments are only supported for PayU and Razorpay.',
        );
      },
    );
  });

  group('PaymentProcessingScreen error formatting & sandbox banner', () {
    test(
      'formatPaymentError surfaces ApiException detail and hides raw errors',
      () {
        const apiError = ApiException(
          'Sandbox payments are only supported for Testpress-managed PayU and Razorpay gateways.',
          type: ApiErrorType.badRequest,
          statusCode: 400,
        );
        final rawError = StateError('Internal stack detail');

        expect(
          PaymentProcessingScreen.formatPaymentError(apiError),
          'Sandbox payments are only supported for Testpress-managed PayU and Razorpay gateways.',
        );
        expect(
          PaymentProcessingScreen.formatPaymentError(rawError),
          'Payment could not be started. Please try again.',
        );
      },
    );

    testWidgets('shows SandboxPaymentBanner for completed sandbox order', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: DesignProvider(
              config: DesignConfig.light(),
              child: PaymentProcessingScreen(
                createOrder: () async => const OrderDto(
                  id: 1,
                  status: 'Completed',
                  total: '100.00',
                  subtotal: '100.00',
                  isTestPayment: true,
                ),
                dataSource: _FakeDataSource(),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text(SandboxPaymentBanner.title), findsOneWidget);
      expect(find.text(SandboxPaymentBanner.description), findsOneWidget);
    });

    testWidgets(
      'hides SandboxPaymentBanner for live order and shows clean 400 error',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: DesignProvider(
                config: DesignConfig.light(),
                child: PaymentProcessingScreen(
                  createOrder: () async => throw const ApiException(
                    'Sandbox users cannot initiate live payments.',
                    type: ApiErrorType.badRequest,
                    statusCode: 400,
                  ),
                  dataSource: _FakeDataSource(),
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text(SandboxPaymentBanner.title), findsNothing);
        expect(
          find.text('Sandbox users cannot initiate live payments.'),
          findsOneWidget,
        );
      },
    );
  });
}
