import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/data/models/order_model.dart';
import 'package:shop_hub/state/auth_controller.dart';

final userOrdersProvider = StreamProvider.family<List<OrderModel>, String>((
  ref,
  userId,
) {
  return ref.watch(firestoreServiceProvider).streamUserOrders(userId);
});

final allOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  return ref.watch(firestoreServiceProvider).streamAllOrders();
});

final orderDetailProvider = StreamProvider.family<OrderModel?, String>((
  ref,
  orderId,
) {
  return ref.watch(firestoreServiceProvider).streamOrder(orderId);
});
