import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shop_hub/config/app_constants.dart';

Map<String, dynamic> _asMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.title,
    required this.selectedColor,
    this.selectedSize,
    required this.quantity,
    required this.price,
    required this.imageUrl,
  });

  final String productId;
  final String title;
  final String selectedColor;
  final String? selectedSize;
  final int quantity;
  final double price;
  final String imageUrl;

  double get lineTotal => price * quantity;

  factory OrderItem.fromMap(Map<String, dynamic> data) => OrderItem(
    productId: data['productId'] as String? ?? '',
    title: data['title'] as String? ?? '',
    selectedColor: data['selectedColor'] as String? ?? '',
    selectedSize: data['selectedSize'] as String?,
    quantity: (data['quantity'] as num?)?.toInt() ?? 1,
    price: (data['price'] as num?)?.toDouble() ?? 0.0,
    imageUrl: data['imageUrl'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => <String, dynamic>{
    'productId': productId,
    'title': title,
    'selectedColor': selectedColor,
    'selectedSize': selectedSize,
    'quantity': quantity,
    'price': price,
    'imageUrl': imageUrl,
  };
}

class DeliveryLocation {
  const DeliveryLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  final double latitude;
  final double longitude;
  final String address;

  factory DeliveryLocation.fromMap(Map<String, dynamic> data) =>
      DeliveryLocation(
        latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
        address: data['address'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
  };
}

class PaymentDetails {
  const PaymentDetails({
    required this.method,
    required this.transactionId,
    required this.senderNumber,
  });

  final String method;
  final String transactionId;
  final String senderNumber;

  factory PaymentDetails.fromMap(Map<String, dynamic> data) => PaymentDetails(
    method: data['method'] as String? ?? '',
    transactionId: data['transactionId'] as String? ?? '',
    senderNumber: data['senderNumber'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => <String, dynamic>{
    'method': method,
    'transactionId': transactionId,
    'senderNumber': senderNumber,
  };
}

class OrderModel {
  const OrderModel({
    required this.orderId,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.items,
    required this.totalAmount,
    required this.deliveryLocation,
    required this.paymentDetails,
    required this.paymentStatus,
    required this.orderStatus,
    this.createdAt,
  });

  final String orderId;
  final String userId;
  final String userName;
  final String userPhone;
  final List<OrderItem> items;
  final double totalAmount;
  final DeliveryLocation deliveryLocation;
  final PaymentDetails paymentDetails;
  final String paymentStatus;
  final String orderStatus;
  final Timestamp? createdAt;

  bool get isPaid => paymentStatus == AppConstants.paymentPaid;

  factory OrderModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawItems = data['items'];
    final items = rawItems is List
        ? rawItems.map((item) => OrderItem.fromMap(_asMap(item))).toList()
        : <OrderItem>[];

    return OrderModel(
      orderId: doc.id,
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      userPhone: data['userPhone'] as String? ?? '',
      items: items,
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
      deliveryLocation: DeliveryLocation.fromMap(
        _asMap(data['deliveryLocation']),
      ),
      paymentDetails: PaymentDetails.fromMap(_asMap(data['paymentDetails'])),
      paymentStatus:
          data['paymentStatus'] as String? ?? AppConstants.paymentPending,
      orderStatus:
          data['orderStatus'] as String? ?? AppConstants.orderProcessing,
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'orderId': orderId,
    'userId': userId,
    'userName': userName,
    'userPhone': userPhone,
    'items': items.map((item) => item.toMap()).toList(),
    'totalAmount': totalAmount,
    'deliveryLocation': deliveryLocation.toMap(),
    'paymentDetails': paymentDetails.toMap(),
    'paymentStatus': paymentStatus,
    'orderStatus': orderStatus,
    'createdAt': createdAt ?? FieldValue.serverTimestamp(),
  };
}
