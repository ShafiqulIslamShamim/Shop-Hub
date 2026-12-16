import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/data/models/cart_item.dart';
import 'package:shop_hub/data/models/product_model.dart';

class CartState {
  const CartState(this.items);

  final List<CartItem> items;

  int get count => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.lineTotal);

  bool get isEmpty => items.isEmpty;
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => const CartState(<CartItem>[]);

  void add(
    ProductModel product, {
    required String selectedColor,
    String? selectedSize,
    int quantity = 1,
  }) {
    if (quantity < 1) return;
    final item = CartItem(
      product: product,
      selectedColor: selectedColor,
      selectedSize: selectedSize,
      quantity: quantity,
    );
    final index = state.items.indexWhere((element) => element.key == item.key);
    if (index == -1) {
      state = CartState(<CartItem>[...state.items, item]);
      return;
    }
    final updated = <CartItem>[...state.items];
    updated[index] = updated[index].copyWith(
      quantity: updated[index].quantity + quantity,
    );
    state = CartState(updated);
  }

  void setQuantity(String key, int quantity) {
    if (quantity < 1) {
      remove(key);
      return;
    }
    final updated = state.items.map((item) {
      return item.key == key ? item.copyWith(quantity: quantity) : item;
    }).toList();
    state = CartState(updated);
  }

  void increment(String key) {
    final index = state.items.indexWhere((element) => element.key == key);
    if (index == -1) return;
    setQuantity(key, state.items[index].quantity + 1);
  }

  void decrement(String key) {
    final index = state.items.indexWhere((element) => element.key == key);
    if (index == -1) return;
    setQuantity(key, state.items[index].quantity - 1);
  }

  void remove(String key) {
    state = CartState(state.items.where((item) => item.key != key).toList());
  }

  void clear() => state = const CartState(<CartItem>[]);
}

final cartProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);
