import 'dart:convert';

class WishlistProduct {
  final String productId;
  final String productName;
  final double price;
  final String? imageUrl;
  final String? categoryName;
  final bool isAvailable;

  WishlistProduct({
    required this.productId,
    required this.productName,
    required this.price,
    this.imageUrl,
    this.categoryName,
    this.isAvailable = true,
  });

  String get formattedPrice {
    return '${price.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    )}원';
  }

  factory WishlistProduct.fromJson(Map<String, dynamic> json) {
    return WishlistProduct(
      productId: json['productId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl']?.toString(),
      categoryName: json['categoryName']?.toString(),
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'price': price,
      'imageUrl': imageUrl,
      'categoryName': categoryName,
      'isAvailable': isAvailable,
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}