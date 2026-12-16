import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/config/payment_config.dart';
import 'package:shop_hub/data/models/product_model.dart';
import 'package:shop_hub/state/auth_controller.dart';

final productsProvider = StreamProvider<List<ProductModel>>((ref) {
  return ref.watch(firestoreServiceProvider).streamProducts();
});

final productDetailProvider = StreamProvider.family<ProductModel?, String>((
  ref,
  productId,
) {
  return ref.watch(firestoreServiceProvider).streamProduct(productId);
});

/// Live payment instructions from `settings/payment`, with bundled fallback.
final paymentConfigProvider = StreamProvider<PaymentConfig>((ref) {
  return ref.watch(firestoreServiceProvider).streamPaymentConfig();
});
