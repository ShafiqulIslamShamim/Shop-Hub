import 'package:cloud_firestore/cloud_firestore.dart';

List<String> _stringList(Object? value) => value is List
    ? value.map((element) => element.toString()).toList()
    : <String>[];

class ProductModel {
  const ProductModel({
    required this.productId,
    required this.title,
    required this.description,
    required this.price,
    required this.colors,
    required this.sizes,
    required this.imageUrls,
    required this.inStock,
    this.createdAt,
  });

  final String productId;
  final String title;
  final String description;
  final double price;
  final List<String> colors;
  final List<String> sizes;
  final List<String> imageUrls;
  final bool inStock;
  final Timestamp? createdAt;

  String get primaryImage => imageUrls.isNotEmpty ? imageUrls.first : '';

  factory ProductModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return ProductModel(
      productId: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      colors: _stringList(data['colors']),
      sizes: _stringList(data['sizes']),
      imageUrls: _stringList(data['imageUrls']),
      inStock: data['inStock'] as bool? ?? true,
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'productId': productId,
    'title': title,
    'description': description,
    'price': price,
    'colors': colors,
    'sizes': sizes,
    'imageUrls': imageUrls,
    'inStock': inStock,
    'createdAt': createdAt ?? FieldValue.serverTimestamp(),
  };

  ProductModel copyWith({
    String? productId,
    String? title,
    String? description,
    double? price,
    List<String>? colors,
    List<String>? sizes,
    List<String>? imageUrls,
    bool? inStock,
  }) {
    return ProductModel(
      productId: productId ?? this.productId,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      colors: colors ?? this.colors,
      sizes: sizes ?? this.sizes,
      imageUrls: imageUrls ?? this.imageUrls,
      inStock: inStock ?? this.inStock,
      createdAt: createdAt,
    );
  }
}
