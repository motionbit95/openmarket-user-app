import 'package:json_annotation/json_annotation.dart';
import 'product_model.dart';

part 'cart_item_model.g.dart';

@JsonSerializable()
class CartItem {
  final String id;
  
  @JsonKey(name: 'product_id')
  final String productId;
  
  final Product product;
  final int quantity;
  
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  const CartItem({
    required this.id,
    required this.productId,
    required this.product,
    required this.quantity,
    required this.createdAt,
    this.updatedAt,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => _$CartItemFromJson(json);
  Map<String, dynamic> toJson() => _$CartItemToJson(this);

  // 총 가격 (할인 적용된 가격 * 수량)
  double get totalPrice => product.finalPrice * quantity;

  // 원래 총 가격 (할인 전 가격 * 수량)
  double get originalTotalPrice => product.price * quantity;

  // 총 할인 금액
  double get totalDiscount => originalTotalPrice - totalPrice;

  // 할인이 있는지 확인
  bool get hasDiscount => product.hasDiscount;

  // 포맷된 총 가격
  String get formattedTotalPrice {
    return '${totalPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }

  // 포맷된 원래 총 가격
  String get formattedOriginalTotalPrice {
    return '${originalTotalPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }

  // 포맷된 총 할인 금액
  String get formattedTotalDiscount {
    return '${totalDiscount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }

  // 재고 확인
  bool get isAvailable => product.isAvailable && quantity <= product.stock;

  // 재고 부족 여부
  bool get isOutOfStock => !product.isAvailable || quantity > product.stock;

  // 수량 변경된 새 CartItem 생성
  CartItem copyWith({
    String? id,
    String? productId,
    Product? product,
    int? quantity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'CartItem{id: $id, productId: $productId, quantity: $quantity, totalPrice: $totalPrice}';
  }
}

// 장바구니 요약 정보를 위한 클래스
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

  // 포맷된 소계
  String get formattedSubtotal {
    return '${subtotal.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }

  // 포맷된 총 할인 금액
  String get formattedTotalDiscount {
    return '${totalDiscount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }

  // 포맷된 배송비
  String get formattedShippingFee {
    if (shippingFee == 0) {
      return '무료';
    }
    return '${shippingFee.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }

  // 포맷된 최종 금액
  String get formattedFinalTotal {
    return '${finalTotal.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }

  // 무료배송까지 남은 금액 (예: 50,000원 이상 무료배송)
  double getRemainingForFreeShipping({double freeShippingThreshold = 50000}) {
    if (subtotal >= freeShippingThreshold) return 0;
    return freeShippingThreshold - subtotal;
  }

  // 포맷된 무료배송까지 남은 금액
  String getFormattedRemainingForFreeShipping({double freeShippingThreshold = 50000}) {
    final remaining = getRemainingForFreeShipping(freeShippingThreshold: freeShippingThreshold);
    if (remaining <= 0) return '';
    
    return '${remaining.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }
}