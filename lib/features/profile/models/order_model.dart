import 'dart:convert';

// Type alias for backward compatibility
typedef OrderProduct = OrderItem;

enum OrderStatus {
  pending('PENDING', '주문확인중'),
  confirmed('CONFIRMED', '주문확인'),
  preparing('PREPARING', '상품준비중'),
  shipped('SHIPPED', '배송중'),
  delivered('DELIVERED', '배송완료'),
  cancelled('CANCELLED', '주문취소'),
  refunded('REFUNDED', '환불완료');

  const OrderStatus(this.value, this.displayName);
  final String value;
  final String displayName;

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => OrderStatus.pending,
    );
  }
}

enum PaymentStatus {
  pending('PENDING', '결제대기'),
  completed('COMPLETED', '결제완료'),
  failed('FAILED', '결제실패'),
  cancelled('CANCELLED', '결제취소'),
  refunded('REFUNDED', '환불완료');

  const PaymentStatus(this.value, this.displayName);
  final String value;
  final String displayName;

  static PaymentStatus fromString(String value) {
    return PaymentStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final String? imageUrl;
  final int quantity;
  final double price;
  final double totalPrice;

  OrderItem({
    required this.productId,
    required this.productName,
    this.imageUrl,
    required this.quantity,
    required this.price,
    required this.totalPrice,
  });

  String get formattedPrice {
    return '${price.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    )}원';
  }

  String get formattedTotalPrice {
    return '${totalPrice.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    )}원';
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString(),
      quantity: json['quantity'] ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'imageUrl': imageUrl,
      'quantity': quantity,
      'price': price,
      'totalPrice': totalPrice,
    };
  }
}

class Order {
  final String id;
  final String orderNumber;
  final String userId;
  final String recipient;
  final String phone;
  final String address1;
  final String? address2;
  final double totalAmount;
  final double finalAmount;
  final OrderStatus orderStatus;
  final PaymentStatus paymentStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.recipient,
    required this.phone,
    required this.address1,
    this.address2,
    required this.totalAmount,
    required this.finalAmount,
    required this.orderStatus,
    required this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
    this.items = const [],
  });

  String get formattedTotalAmount {
    return '${totalAmount.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    )}원';
  }

  String get formattedFinalAmount {
    return '${finalAmount.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    )}원';
  }

  String get fullAddress {
    return '$address1${address2?.isNotEmpty == true ? ' $address2' : ''}';
  }

  bool get canCancel {
    return orderStatus == OrderStatus.pending || 
           orderStatus == OrderStatus.confirmed;
  }

  String? get deliveryMemo => null; // Not supported by backend yet

  List<OrderItem> get products => items;

  String get paymentMethod => 'Unknown'; // Not supported by backend yet

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id']?.toString() ?? '',
      orderNumber: json['orderNumber']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      recipient: json['recipient']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address1: json['address1']?.toString() ?? '',
      address2: json['address2']?.toString(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      finalAmount: (json['finalAmount'] as num?)?.toDouble() ?? 0.0,
      orderStatus: OrderStatus.fromString(json['orderStatus']?.toString() ?? ''),
      paymentStatus: PaymentStatus.fromString(json['paymentStatus']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderNumber': orderNumber,
      'userId': userId,
      'recipient': recipient,
      'phone': phone,
      'address1': address1,
      'address2': address2,
      'totalAmount': totalAmount,
      'finalAmount': finalAmount,
      'orderStatus': orderStatus.value,
      'paymentStatus': paymentStatus.value,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}