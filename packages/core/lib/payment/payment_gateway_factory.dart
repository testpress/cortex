import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/config/institute_settings.dart';
import '../data/models/store_models.dart';
import '../data/sources/data_source.dart';
import 'payment_handler.dart';
import 'payu_handler.dart';
import 'razorpay_handler.dart';

enum PaymentResultStatus { success, failed, pending, cancelled }

class PaymentResult {
  final PaymentResultStatus status;
  final String? message;
  final String? redirectRoute;

  PaymentResult({required this.status, this.message, this.redirectRoute});
}

class PaymentGatewayFactory {
  final DataSource dataSource;
  final PaymentHandler Function(String gateway)? handlerBuilder;
  PaymentHandler? _activeHandler;

  PaymentGatewayFactory({required this.dataSource, this.handlerBuilder});

  /// Resolve the payment gateway using backend order metadata first, falling
  /// back to institute settings only when the order carries no gateway hint.
  static String resolveGateway(OrderDto order, {InstituteSettings? settings}) {
    final apiKey = order.apiKey?.trim().toLowerCase() ?? '';
    final pgUrl = order.pgUrl?.trim().toLowerCase() ?? '';
    final orderId = order.orderId?.trim().toLowerCase() ?? '';

    if (apiKey.startsWith('rzp_') ||
        pgUrl.contains('razorpay') ||
        orderId.startsWith('order_')) {
      return 'razorpay';
    }
    if (pgUrl.contains('payu')) {
      return 'payubiz';
    }
    if (pgUrl.contains('stripe')) {
      return 'stripe';
    }

    final configured = settings?.currentPaymentApp.trim().toLowerCase() ?? '';
    if (configured.isNotEmpty) {
      return configured;
    }
    return 'payubiz';
  }

  /// Dynamically select and start the payment flow
  Future<PaymentResult> startPayment(
    OrderDto order, {
    InstituteSettings? settings,
  }) async {
    final gateway = resolveGateway(order, settings: settings);

    if (gateway == 'razorpay') {
      _activeHandler = handlerBuilder?.call(gateway) ?? RazorpayHandler();
    } else if (gateway == 'payubiz' || gateway == 'payu') {
      _activeHandler =
          handlerBuilder?.call(gateway) ??
          PayUHandler(
            generateHashCallback: (hashString) async {
              return await dataSource.generatePayUHash(hashString);
            },
          );
    } else if (gateway == 'stripe') {
      return PaymentResult(
        status: PaymentResultStatus.failed,
        message: 'Stripe is not currently supported in this version.',
      );
    } else {
      return PaymentResult(
        status: PaymentResultStatus.failed,
        message: order.isTestPayment
            ? 'Sandbox payments are only supported for PayU and Razorpay.'
            : 'Unsupported payment gateway: $gateway',
      );
    }

    return _launchHandler(order);
  }

  Future<PaymentResult> _launchHandler(OrderDto order) async {
    if (_activeHandler == null) {
      return PaymentResult(
        status: PaymentResultStatus.failed,
        message: 'No handler initialized',
      );
    }

    final completer = Completer<PaymentResult>();
    final PaymentResult result;

    try {
      await _activeHandler!.startPayment(
        order: order,
        onResult: (status, message) {
          if (!completer.isCompleted) {
            if (status == 'Completed') {
              completer.complete(
                PaymentResult(
                  status: PaymentResultStatus.success,
                  message: message,
                ),
              );
            } else if (status == 'Cancelled') {
              completer.complete(
                PaymentResult(
                  status: PaymentResultStatus.cancelled,
                  message: message,
                ),
              );
            } else {
              completer.complete(
                PaymentResult(
                  status: PaymentResultStatus.failed,
                  message: message,
                ),
              );
            }
          }
        },
      );

      result = await completer.future;
    } finally {
      _activeHandler?.dispose();
      _activeHandler = null;
    }

    // Verify the payment status with our backend if the SDK reported success
    if (result.status == PaymentResultStatus.success) {
      try {
        final orderIdentifier = order.orderId ?? order.id.toString();
        final refreshedOrder = await dataSource.refreshOrderStatus(
          orderIdentifier,
        );
        if (refreshedOrder.status == 'Completed') {
          return PaymentResult(
            status: PaymentResultStatus.success,
            message: 'Payment verified successfully',
          );
        } else {
          return PaymentResult(
            status: PaymentResultStatus.pending,
            message: 'Payment is processing: ${refreshedOrder.status}',
          );
        }
      } catch (e, stackTrace) {
        debugPrint('Payment verification error: $e\n$stackTrace');
        return PaymentResult(
          status: PaymentResultStatus.failed,
          message: 'Failed to verify payment with server',
        );
      }
    }

    return result;
  }
}
