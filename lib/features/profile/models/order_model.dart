enum OrderStatus {
  pending('PENDING', '주문 접수'),
  confirmed('CONFIRMED', '주문 확인'),
  preparing('PREPARING', '상품 준비 중'),
  shipped('SHIPPED', '배송 중'),
  delivered('DELIVERED', '배송 완료'),
  cancelled('CANCELLED', '주문 취소'),
  refunded('REFUNDED', '환불 완료');

  const OrderStatus(this.code, this.displayName);
  final String code;
  final String displayName;

  static OrderStatus fromCode(String code) {
    return OrderStatus.values.firstWhere(
      (status) => status.code == code,
      orElse: () => OrderStatus.pending,
    );
  }
}

enum PaymentStatus {
  pending('PENDING', '결제 대기'),
  completed('COMPLETED', '결제 완료'),
  failed('FAILED', '결제 실패'),
  cancelled('CANCELLED', '결제 취소'),
  refunded('REFUNDED', '환불 완료');

  const PaymentStatus(this.code, this.displayName);
  final String code;
  final String displayName;

  static PaymentStatus fromCode(String code) {
    return PaymentStatus.values.firstWhere(
      (status) => status.code == code,
      orElse: () => PaymentStatus.pending,
    );
  }
}

enum PaymentMethod {
  card('CARD', '신용카드'),
  bankTransfer('BANK_TRANSFER', '계좌이체'),
  virtualAccount('VIRTUAL_ACCOUNT', '가상계좌'),
  phone('PHONE', '휴대폰'),
  kakaoPay('KAKAO_PAY', '카카오페이'),
  naverPay('NAVER_PAY', '네이버페이'),
  tossPay('TOSS_PAY', '토스페이');

  const PaymentMethod(this.code, this.displayName);
  final String code;
  final String displayName;

  static PaymentMethod fromCode(String code) {
    return PaymentMethod.values.firstWhere(
      (method) => method.code == code,
      orElse: () => PaymentMethod.card,
    );
  }
}

class OrderProduct {
  final String productId;
  final String productName;
  final String? imageUrl;
  final int quantity;
  final double price;
  final double totalPrice;

  OrderProduct({
    required this.productId,
    required this.productName,
    this.imageUrl,
    required this.quantity,
    required this.price,
    required this.totalPrice,
  });

  factory OrderProduct.fromJson(Map<String, dynamic> json) {
    return OrderProduct(
      productId: json['productId']?.toString() ?? '',
      productName: json['productName'] ?? '',
      imageUrl: json['imageUrl'],
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
    );
  }

  String get formattedPrice {
    return '₩${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  String get formattedTotalPrice {
    return '₩${totalPrice.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }
}

class Order {
  final String id;
  final String orderNumber;
  final String userId;
  final String recipient;
  final String phone;
  final String address1;
  final String address2;
  final double totalAmount;
  final double finalAmount;
  final OrderStatus orderStatus;
  final PaymentStatus paymentStatus;
  final PaymentMethod paymentMethod;
  final String? deliveryMemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderProduct> products;

  Order({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.recipient,
    required this.phone,
    required this.address1,
    required this.address2,
    required this.totalAmount,
    required this.finalAmount,
    required this.orderStatus,
    required this.paymentStatus,
    required this.paymentMethod,
    this.deliveryMemo,
    required this.createdAt,
    required this.updatedAt,
    required this.products,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id']?.toString() ?? '',
      orderNumber: json['orderNumber'] ?? '',
      userId: json['userId']?.toString() ?? '',
      recipient: json['recipient'] ?? '',
      phone: json['phone'] ?? '',
      address1: json['address1'] ?? '',
      address2: json['address2'] ?? '',
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      finalAmount: (json['finalAmount'] ?? 0).toDouble(),
      orderStatus: OrderStatus.fromCode(json['orderStatus'] ?? 'PENDING'),
      paymentStatus: PaymentStatus.fromCode(json['paymentStatus'] ?? 'PENDING'),
      paymentMethod: PaymentMethod.fromCode(json['paymentMethod'] ?? 'CARD'),
      deliveryMemo: json['deliveryMemo'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      products: (json['products'] as List<dynamic>?)
              ?.map((p) => OrderProduct.fromJson(p))
              .toList() ??
          [],
    );
  }

  String get formattedTotalAmount {
    return '₩${totalAmount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  String get formattedFinalAmount {
    return '₩${finalAmount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  String get fullAddress {
    return '$address1 $address2';
  }

  bool get canCancel {
    return orderStatus == OrderStatus.pending || 
           orderStatus == OrderStatus.confirmed;
  }

  String get productSummary {
    if (products.isEmpty) return '상품 정보 없음';
    if (products.length == 1) return products.first.productName;
    return '${products.first.productName} 외 ${products.length - 1}건';
  }
}