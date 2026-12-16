import 'payment_method.dart';

/// Strategy interface for processing payments.
/// This allows the Open-Closed principle for adding new payment gateways (InstaPay, Vodafone Cash)
/// without modifying the core checkout engine.
abstract class PaymentStrategy {
  /// The payment method this strategy handles.
  PaymentMethod get method;

  /// Processes the payment for a given total amount and order ID.
  /// Returns a transaction ID on success, or throws an exception on failure.
  Future<String> processPayment({
    required String orderId,
    required double amount,
    required String currency,
  });

  /// Verifies if a previously processed payment was successful.
  Future<bool> verifyPayment(String transactionId);
}
