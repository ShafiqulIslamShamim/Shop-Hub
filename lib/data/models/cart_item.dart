import 'package:shop_hub/data/models/product_model.dart';

class CartItem {
  const CartItem({
    required this.product,
    required this.selectedColor,
    this.selectedSize,
    this.quantity = 1,
  });

  final ProductModel product;
  final String selectedColor;
  final String? selectedSize;
  final int quantity;

  /// Unique identity so the same product with different variants is a separate line.
  String get key => '${product.productId}|$selectedColor|${selectedSize ?? ''}';

  double get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
    product: product,
    selectedColor: selectedColor,
    selectedSize: selectedSize,
    quantity: quantity ?? this.quantity,
  );
}
