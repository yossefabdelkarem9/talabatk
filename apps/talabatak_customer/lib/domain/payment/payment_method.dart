/// Defines the supported payment methods for the Talabatak Marketplace.
enum PaymentMethod {
  /// Cash on delivery. The default and currently only active method.
  cash,

  /// Vodafone Cash mobile wallet payment.
  vodafoneCash,

  /// InstaPay direct bank transfer.
  instaPay,

  /// Credit/Debit card payment via gateway.
  creditCard,
}
