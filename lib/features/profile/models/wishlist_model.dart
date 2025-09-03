class WishlistProduct {
  final String productId;
  final String productName;
  final double price;
  final String? imageUrl;
  final String? categoryName;
  final bool isAvailable;
  final DateTime addedAt;

  WishlistProduct({
    required this.productId,
    required this.productName,
    required this.price,
    this.imageUrl,
    this.categoryName,
    required this.isAvailable,
    required this.addedAt,
  });

  factory WishlistProduct.fromJson(Map<String, dynamic> json) {
    return WishlistProduct(
      productId: json['productId']?.toString() ?? '',
      productName: json['productName'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'],
      categoryName: json['categoryName'],
      isAvailable: json['isAvailable'] ?? true,
      addedAt: DateTime.parse(json['addedAt'] ?? DateTime.now().toIso8601String()),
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
      'addedAt': addedAt.toIso8601String(),
    };
  }

  String get formattedPrice {
    return '₩${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }
}