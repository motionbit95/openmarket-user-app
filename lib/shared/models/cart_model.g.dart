// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartItem _$CartItemFromJson(Map<String, dynamic> json) => CartItem(
      id: json['id'] as String,
      productId: json['productId'] as String,
      skuId: json['skuId'] as String?,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      productName: json['productName'] as String,
      skuCode: json['skuCode'] as String?,
      skuDisplayName: json['skuDisplayName'] as String?,
      optionSnapshot: json['optionSnapshot'] as Map<String, dynamic>?,
      product: json['product'] == null
          ? null
          : Product.fromJson(json['product'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$CartItemToJson(CartItem instance) => <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'skuId': instance.skuId,
      'quantity': instance.quantity,
      'unitPrice': instance.unitPrice,
      'totalPrice': instance.totalPrice,
      'productName': instance.productName,
      'skuCode': instance.skuCode,
      'skuDisplayName': instance.skuDisplayName,
      'optionSnapshot': instance.optionSnapshot,
      'product': instance.product,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

Cart _$CartFromJson(Map<String, dynamic> json) => Cart(
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => CartItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      totalDiscount: (json['totalDiscount'] as num?)?.toDouble() ?? 0,
      finalAmount: (json['finalAmount'] as num?)?.toDouble() ?? 0,
      totalQuantity: (json['totalQuantity'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$CartToJson(Cart instance) => <String, dynamic>{
      'items': instance.items,
      'totalAmount': instance.totalAmount,
      'totalDiscount': instance.totalDiscount,
      'finalAmount': instance.finalAmount,
      'totalQuantity': instance.totalQuantity,
    };

CartResponse _$CartResponseFromJson(Map<String, dynamic> json) => CartResponse(
      success: json['success'] as bool,
      data: Cart.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$CartResponseToJson(CartResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

CartSummary _$CartSummaryFromJson(Map<String, dynamic> json) => CartSummary(
      totalItems: (json['totalItems'] as num).toInt(),
      totalQuantity: (json['totalQuantity'] as num).toInt(),
      subtotal: (json['subtotal'] as num).toDouble(),
      totalDiscount: (json['totalDiscount'] as num).toDouble(),
      shippingFee: (json['shippingFee'] as num).toDouble(),
      finalTotal: (json['finalTotal'] as num).toDouble(),
      hasUnavailableItems: json['hasUnavailableItems'] as bool,
    );

Map<String, dynamic> _$CartSummaryToJson(CartSummary instance) =>
    <String, dynamic>{
      'totalItems': instance.totalItems,
      'totalQuantity': instance.totalQuantity,
      'subtotal': instance.subtotal,
      'totalDiscount': instance.totalDiscount,
      'shippingFee': instance.shippingFee,
      'finalTotal': instance.finalTotal,
      'hasUnavailableItems': instance.hasUnavailableItems,
    };
