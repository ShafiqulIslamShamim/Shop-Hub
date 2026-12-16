import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shop_hub/config/app_constants.dart';
import 'package:shop_hub/config/payment_config.dart';
import 'package:shop_hub/data/models/order_model.dart';
import 'package:shop_hub/data/models/product_model.dart';
import 'package:shop_hub/data/models/user_model.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection(AppConstants.productsCollection);
  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection(AppConstants.ordersCollection);
  CollectionReference<Map<String, dynamic>> get _settings =>
      _db.collection(AppConstants.settingsCollection);

  // ---------------- Users ----------------

  /// Saves the customer's default delivery location at `users/{uid}`.
  Future<void> saveUserLocation(String uid, SavedLocation location) => _db
      .collection(AppConstants.usersCollection)
      .doc(uid)
      .update(<String, dynamic>{'savedLocation': location.toMap()});

  // ---------------- Products ----------------

  Stream<List<ProductModel>> streamProducts() {
    return _products
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(ProductModel.fromFirestore).toList(),
        );
  }

  Stream<ProductModel?> streamProduct(String productId) {
    return _products
        .doc(productId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.exists ? ProductModel.fromFirestore(snapshot) : null,
        );
  }

  Future<void> addProduct(ProductModel product) async {
    final reference = _products.doc();
    await reference.set(product.copyWith(productId: reference.id).toMap());
  }

  Future<void> updateProduct(ProductModel product) async {
    // Keep the original creation timestamp on edits.
    final data = product.toMap()..remove('createdAt');
    await _products.doc(product.productId).update(data);
  }

  Future<void> deleteProduct(String productId) =>
      _products.doc(productId).delete();

  // ---------------- Orders ----------------

  Stream<List<OrderModel>> streamUserOrders(String userId) {
    return _orders
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(OrderModel.fromFirestore).toList(),
        );
  }

  Stream<List<OrderModel>> streamAllOrders() {
    return _orders
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(OrderModel.fromFirestore).toList(),
        );
  }

  Stream<OrderModel?> streamOrder(String orderId) {
    return _orders
        .doc(orderId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.exists ? OrderModel.fromFirestore(snapshot) : null,
        );
  }

  Future<String> createOrder(OrderModel order) async {
    final reference = _orders.doc();
    await reference.set(<String, dynamic>{
      ...order.toMap(),
      'orderId': reference.id,
    });
    return reference.id;
  }

  Future<void> markOrderPaid(String orderId) =>
      _orders.doc(orderId).update({'paymentStatus': AppConstants.paymentPaid});

  Future<void> markOrderPending(String orderId) => _orders.doc(orderId).update({
    'paymentStatus': AppConstants.paymentPending,
  });

  Future<void> updateOrderStatus(String orderId, String status) {
    if (!AppConstants.orderStatuses.contains(status)) {
      throw ArgumentError.value(status, 'status', 'Unsupported order status');
    }
    return _orders.doc(orderId).update({'orderStatus': status});
  }

  Future<void> cancelOrder(String orderId) =>
      updateOrderStatus(orderId, AppConstants.orderCancelled);

  // ---------------- Settings / payment instructions ----------------

  Stream<PaymentConfig> streamPaymentConfig() {
    return _settings.doc(AppConstants.paymentDocument).snapshots().map((
      snapshot,
    ) {
      if (snapshot.exists && snapshot.data() != null) {
        return PaymentConfig.fromMap(snapshot.data()!);
      }
      return PaymentConfigDefaults.config;
    });
  }

  Future<void> savePaymentConfig(PaymentConfig config) => _settings
      .doc(AppConstants.paymentDocument)
      .set(config.toMap(), SetOptions(merge: true));
}
