/// Shared, non-secret constants used across the app.
class AppConstants {
  static const String appName = 'Shop Hub';

  // Roles
  static const String roleUser = 'user';
  static const String roleAdmin = 'admin';

  // Payment statuses
  static const String paymentPending = 'Pending';
  static const String paymentPaid = 'Paid';

  // Order statuses
  static const String orderProcessing = 'Processing';
  static const String orderShipped = 'Shipped';
  static const String orderDelivered = 'Delivered';
  static const String orderCancelled = 'Cancelled';

  static const List<String> orderStatuses = <String>[
    orderProcessing,
    orderShipped,
    orderDelivered,
    orderCancelled,
  ];

  // Firestore collection paths
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';
  static const String settingsCollection = 'settings';
  static const String paymentDocument = 'payment';

  // OAuth clients of the shop-hub-85874 Firebase project.
  // Web client is used as the serverClientId for the Firebase Google credential.
  static const String googleWebClientId =
      '177347939949-ed9nhdn578bb7g2k1rqibv2v7h3u6kr6.apps.googleusercontent.com';
  static const String googleIosClientId =
      '177347939949-3u3nssqv8cv8436ublc9mj1ns8krk805.apps.googleusercontent.com';
}
