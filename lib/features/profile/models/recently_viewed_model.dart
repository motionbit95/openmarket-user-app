import 'dart:convert';

class RecentlyViewedProduct {
  final String productId;
  final String productName;
  final double price;
  final double? originalPrice;
  final String? imageUrl;
  final String? categoryName;
  final bool isAvailable;
  final DateTime viewedAt;

  RecentlyViewedProduct({
    required this.productId,
    required this.productName,
    required this.price,
    this.originalPrice,
    this.imageUrl,
    this.categoryName,
    this.isAvailable = true,
    required this.viewedAt,
  });

  String get formattedPrice {
    return '${price.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    )}원';
  }

  String get formattedOriginalPrice {
    if (originalPrice == null) return '';
    return '${originalPrice!.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    )}원';
  }

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return ((originalPrice! - price) / originalPrice! * 100).round();
  }

  String get formattedViewedAt {
    final now = DateTime.now();
    final difference = now.difference(viewedAt);

    if (difference.inDays > 0) {
      return '${difference.inDays}일 전';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}시간 전';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}분 전';
    } else {
      return '방금 전';
    }
  }

  factory RecentlyViewedProduct.fromJson(Map<String, dynamic> json) {
    return RecentlyViewedProduct(
      productId: json['productId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      originalPrice: (json['originalPrice'] as num?)?.toDouble(),
      imageUrl: json['imageUrl']?.toString(),
      categoryName: json['categoryName']?.toString(),
      isAvailable: json['isAvailable'] ?? true,
      viewedAt: DateTime.tryParse(json['viewedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'price': price,
      'originalPrice': originalPrice,
      'imageUrl': imageUrl,
      'categoryName': categoryName,
      'isAvailable': isAvailable,
      'viewedAt': viewedAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}