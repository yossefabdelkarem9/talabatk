import '../payment/payment_method.dart';
import '../payment/payment_strategy.dart';

/// Repository responsible for abstracting the payment gateway operations.
abstract class PaymentRepository {
  /// Initializes the payment SDKs or configurations if necessary.
  Future<void> initialize();

  /// Gets the appropriate strategy for the selected payment method.
  PaymentStrategy getStrategy(PaymentMethod method);

  /// Returns a list of currently available payment methods for the user.
  Future<List<PaymentMethod>> getAvailableMethods();
}
