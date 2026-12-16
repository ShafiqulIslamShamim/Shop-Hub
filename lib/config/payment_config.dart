/// Model for the payment instructions shown to users at checkout.
///
/// Stored at `settings/payment` in Firestore so admins can edit it live.
/// Falls back to [PaymentConfigDefaults] when that document does not exist.
class PaymentConfig {
  const PaymentConfig({
    required this.instructions,
    required this.methods,
    required this.numbers,
    List<String>? payNowMethods,
  }) : payNowMethods = payNowMethods ?? PaymentConfigDefaults.payNowMethods;

  /// Top-level choices: [PaymentConfigDefaults.payNow] / [PaymentConfigDefaults.cashOnDelivery].
  final String instructions;
  final List<String> methods;

  /// Providers shown after the user chooses "Pay now" (bKash, Nagad, ...).
  final List<String> payNowMethods;

  final Map<String, String> numbers;

  factory PaymentConfig.fromMap(Map<String, dynamic> data) {
    final rawNumbers = data['numbers'];
    final parsedNumbers = <String, String>{};
    if (rawNumbers is Map) {
      rawNumbers.forEach(
        (key, value) => parsedNumbers[key.toString()] = value.toString(),
      );
    }

    final rawMethods = data['methods'];
    final storedMethods = rawMethods is List
        ? rawMethods.map((e) => e.toString()).toList()
        : <String>[];
    // Older documents listed bKash/Nagad directly. Upgrade them to the new
    // two-choice model; keep any custom top-level options the admin added.
    final methods = storedMethods.any(PaymentConfigDefaults.methods.contains)
        ? storedMethods
        : PaymentConfigDefaults.methods;

    final rawPayNowMethods = data['payNowMethods'];
    final parsedPayNowMethods = rawPayNowMethods is List
        ? rawPayNowMethods.map((e) => e.toString()).toList()
        : <String>[];

    return PaymentConfig(
      instructions: (data['instructions'] as String?)?.trim().isNotEmpty == true
          ? data['instructions'] as String
          : PaymentConfigDefaults.instructions,
      methods: methods.isEmpty ? PaymentConfigDefaults.methods : methods,
      payNowMethods: parsedPayNowMethods.isEmpty
          ? PaymentConfigDefaults.payNowMethods
          : parsedPayNowMethods,
      numbers: parsedNumbers.isEmpty
          ? PaymentConfigDefaults.numbers
          : parsedNumbers,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'instructions': instructions,
    'methods': methods,
    'payNowMethods': payNowMethods,
    'numbers': numbers,
  };
}

/// Bundled defaults. Edit these values, or override them from Firestore.
class PaymentConfigDefaults {
  static const String payNow = 'Pay now';
  static const String cashOnDelivery = 'Cash on Delivery';

  static const String instructions =
      'Pay now: send the exact order amount to one of the numbers below, then '
      'enter the payment details at checkout. Cash on Delivery: pay in cash '
      'when your order arrives. Your order stays unpaid until an admin '
      'verifies the transaction.';

  static const List<String> methods = <String>[payNow, cashOnDelivery];

  static const List<String> payNowMethods = <String>[
    'bKash',
    'Nagad',
    'Bank Transfer',
  ];

  static const Map<String, String> numbers = <String, String>{
    'bKash': '01700-000000',
    'Nagad': '01800-000000',
    'Bank Transfer': 'Bank: Example Bank, A/C 0000000000, Branch: Main',
  };

  static PaymentConfig get config => PaymentConfig(
    instructions: instructions,
    methods: methods,
    payNowMethods: payNowMethods,
    numbers: numbers,
  );

  static Map<String, dynamic> get toMap => config.toMap();
}
