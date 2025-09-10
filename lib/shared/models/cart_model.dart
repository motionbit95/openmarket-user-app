import 'package:json_annotation/json_annotation.dart';
import 'product_model.dart';

part 'cart_model.g.dart';

@JsonSerializable()
class CartItem {
  final String id;
  final String productId;
  final String? skuId;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String productName;
  final String? skuCode;
  final String? skuDisplayName;
  final Map<String, dynamic>? optionSnapshot;
  final Product? product; // 상품 정보
  final DateTime createdAt;
  final DateTime? updatedAt;

  const CartItem({
    required this.id,
    required this.productId,
    this.skuId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.productName,
    this.skuCode,
    this.skuDisplayName,
    this.optionSnapshot,
    this.product,
    required this.createdAt,
    this.updatedAt,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => _$CartItemFromJson(json);
  Map<String, dynamic> toJson() => _$CartItemToJson(this);

  // 로컬 장바구니용 생성자 (서버 ID 없음)
  CartItem.local({
    required this.productId,
    this.skuId,
    required this.quantity,
    required this.unitPrice,
    required this.productName,
    this.skuCode,
    this.skuDisplayName,
    this.optionSnapshot,
    this.product,
  }) : id = DateTime.now().millisecondsSinceEpoch.toString(),
       totalPrice = unitPrice * quantity,
       createdAt = DateTime.now(),
       updatedAt = null;

  CartItem copyWith({
    String? id,
    String? productId,
    String? skuId,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    String? productName,
    String? skuCode,
    String? skuDisplayName,
    Map<String, dynamic>? optionSnapshot,
    Product? product,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      skuId: skuId ?? this.skuId,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? (unitPrice ?? this.unitPrice) * (quantity ?? this.quantity),
      productName: productName ?? this.productName,
      skuCode: skuCode ?? this.skuCode,
      skuDisplayName: skuDisplayName ?? this.skuDisplayName,
      optionSnapshot: optionSnapshot ?? this.optionSnapshot,
      product: product ?? this.product,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // 유용한 getter들
  String get displayName => skuDisplayName ?? productName;
  String get formattedUnitPrice => '${unitPrice.toStringAsFixed(0)}원';
  String get formattedTotalPrice => '${totalPrice.toStringAsFixed(0)}원';
  bool get hasOptions => optionSnapshot != null && optionSnapshot!.isNotEmpty;
  
  // 옵션 문자열 (예: "사이즈: L, 색상: 블랙")
  String? get optionString {
    if (!hasOptions) return null;
    
    final options = <String>[];
    optionSnapshot!.forEach((key, value) {
      options.add('$key: $value');
    });
    return options.join(', ');
  }

  // 재고 부족 여부 (임시로 false 반환, 나중에 실제 구현)
  bool get isOutOfStock => false;
  
  // 할인 금액 계산
  double get totalDiscount {
    if (product?.prices != null && product!.prices!.discountRate > 0) {
      final originalTotal = product!.prices!.originalPrice * quantity;
      final saleTotal = product!.prices!.salePrice * quantity;
      return originalTotal - saleTotal;
    }
    return 0.0;
  }
}

@JsonSerializable()
class Cart {
  final List<CartItem> items;
  final double totalAmount;
  final double totalDiscount;
  final double finalAmount;
  final int totalQuantity;

  const Cart({
    this.items = const [],
    this.totalAmount = 0,
    this.totalDiscount = 0,
    this.finalAmount = 0,
    this.totalQuantity = 0,
  });

  factory Cart.fromJson(Map<String, dynamic> json) => _$CartFromJson(json);
  Map<String, dynamic> toJson() => _$CartToJson(this);

  // 계산된 값들로 새 Cart 생성
  factory Cart.fromItems(List<CartItem> items) {
    final totalAmount = items.fold<double>(0, (sum, item) => sum + item.totalPrice);
    final totalQuantity = items.fold<int>(0, (sum, item) => sum + item.quantity);
    
    // 할인 계산 로직
    double totalDiscount = 0;
    for (final item in items) {
      if (item.product?.prices != null && item.product!.prices!.discountRate > 0) {
        final itemOriginalPrice = item.product!.prices!.originalPrice * item.quantity;
        final itemSalePrice = item.product!.prices!.salePrice * item.quantity;
        totalDiscount += (itemOriginalPrice - itemSalePrice);
      }
    }

    final finalAmount = totalAmount - totalDiscount;

    return Cart(
      items: items,
      totalAmount: totalAmount,
      totalDiscount: totalDiscount,
      finalAmount: finalAmount,
      totalQuantity: totalQuantity,
    );
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
  
  String get formattedTotalAmount => '${totalAmount.toStringAsFixed(0)}원';
  String get formattedFinalAmount => '${finalAmount.toStringAsFixed(0)}원';
  String get formattedTotalDiscount => '${totalDiscount.toStringAsFixed(0)}원';

  // 특정 상품이 장바구니에 있는지 확인
  bool containsProduct(String productId, {String? skuId}) {
    return items.any((item) => 
      item.productId == productId && 
      (skuId == null || item.skuId == skuId)
    );
  }

  // 특정 상품의 수량 조회
  int getQuantity(String productId, {String? skuId}) {
    final item = items.firstWhere(
      (item) => item.productId == productId && 
                (skuId == null || item.skuId == skuId),
      orElse: () => CartItem.local(
        productId: productId,
        quantity: 0,
        unitPrice: 0,
        productName: '',
      ),
    );
    return item.quantity;
  }

  Cart copyWith({
    List<CartItem>? items,
    double? totalAmount,
    double? totalDiscount,
    double? finalAmount,
    int? totalQuantity,
  }) {
    return Cart(
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      finalAmount: finalAmount ?? this.finalAmount,
      totalQuantity: totalQuantity ?? this.totalQuantity,
    );
  }
}

// API 응답 모델
@JsonSerializable()
class CartResponse {
  final bool success;
  final Cart data;
  final String? message;

  const CartResponse({
    required this.success,
    required this.data,
    this.message,
  });

  factory CartResponse.fromJson(Map<String, dynamic> json) => _$CartResponseFromJson(json);
  Map<String, dynamic> toJson() => _$CartResponseToJson(this);
}

// 장바구니 요약 정보
@JsonSerializable()
class CartSummary {
  final int totalItems;
  final int totalQuantity;
  final double subtotal;
  final double totalDiscount;
  final double shippingFee;
  final double finalTotal;
  final bool hasUnavailableItems;

  const CartSummary({
    required this.totalItems,
    required this.totalQuantity,
    required this.subtotal,
    required this.totalDiscount,
    required this.shippingFee,
    required this.finalTotal,
    required this.hasUnavailableItems,
  });

  factory CartSummary.fromJson(Map<String, dynamic> json) => _$CartSummaryFromJson(json);
  Map<String, dynamic> toJson() => _$CartSummaryToJson(this);

  // 무료 배송까지 남은 금액
  double get remainingForFreeShipping {
    const freeShippingThreshold = 50000.0;
    return freeShippingThreshold - subtotal;
  }

  bool get isFreeShipping => shippingFee == 0.0;

  String get formattedSubtotal => '${subtotal.toStringAsFixed(0)}원';
  String get formattedTotalDiscount => '${totalDiscount.toStringAsFixed(0)}원';
  String get formattedShippingFee => shippingFee == 0 ? '무료' : '${shippingFee.toStringAsFixed(0)}원';
  String get formattedFinalTotal => '${finalTotal.toStringAsFixed(0)}원';
  String get formattedRemainingForFreeShipping => '${remainingForFreeShipping.toStringAsFixed(0)}원';
}