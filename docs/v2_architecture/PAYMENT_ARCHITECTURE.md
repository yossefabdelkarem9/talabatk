# Payment & Financial Architecture

Talabatak V2 requires a robust, extensible payment architecture capable of handling the Egyptian fintech ecosystem while gracefully supporting multi-merchant carts and driver commissions.

## 1. Supported Gateways
- **Cash on Delivery (COD)**
- **Vodafone Cash / E-Wallets**
- **InstaPay**
- **Bank Cards (Visa/Mastercard)**
- *Future expansions*: Paymob, Fawry.

## 2. Abstraction Layer (Clean Architecture)
To prevent vendor lock-in and simplify future integrations, the codebase implements the **Strategy Pattern**.

```dart
abstract class PaymentGateway {
  Future<PaymentResult> initiatePayment(OrderEntity order);
  Future<PaymentStatus> verifyTransaction(String transactionId);
  Widget buildPaymentUI();
}

class PaymobGateway implements PaymentGateway { ... }
class FawryGateway implements PaymentGateway { ... }
```

## 3. The Multi-Merchant Payment Dilemma
**Problem**: The customer pays $100 for a cart containing $60 from Merchant A and $40 from Merchant B. The payment gateway charges a 2.5% fee. How is this reconciled?

### Ledger System
We do not split the charge at the gateway level (which is complex and expensive). 
1. The Payment Gateway processes a single charge of $100 to the central Talabatak Escrow account.
2. A Cloud Function listens for the Webhook confirming payment success.
3. The function creates **Ledger Entries** inside Firestore:

#### Ledger Schema
```json
{
  "ledgerId": "string",
  "subOrderId": "string",
  "merchantId": "string",
  "credit": 55.00, // $60 minus Talabatak commission
  "debit": 0,
  "status": "PENDING_CLEARANCE",
  "createdAt": "timestamp"
}
```

## 4. Wallet & Payout System
- **Merchants**: The Admin Dashboard accumulates Ledger Entries. Merchants request payouts weekly. The Admin marks entries as `CLEARED` and transfers funds via bank transfer or corporate Vodafone Cash.
- **Drivers**: Drivers receive a fixed fee or distance-based fee per delivery. This is added to their `driver_wallet`. If the order is COD, the driver collects cash, meaning their digital wallet balance goes *negative* (they owe Talabatak the merchant's cut). Drivers must settle negative balances via Fawry/InstaPay to remain active.

## 5. Security & Webhooks
- **Idempotency**: All webhook handlers use the `transactionId` as the Firestore document ID to prevent duplicate processing if a gateway sends the webhook twice.
- **Verification**: Callbacks from Vodafone Cash / Paymob are cryptographically verified using HMAC signatures before altering `order` states.
