import 'package:json_annotation/json_annotation.dart';

part 'product_model.g.dart';

@JsonSerializable()
class Product {
  final String id;
  @JsonKey(name: 'product_name')
  final String productName;
  final String description;
  final double price;
  @JsonKey(name: 'discount_price')
  final double? discountPrice;
  @JsonKey(name: 'discount_rate')
  final double? discountRate;
  final int stock;
  @JsonKey(name: 'main_image')
  final String? mainImage;
  final List<String>? images;
  final String category;
  final String? brand;
  final double rating;
  @JsonKey(name: 'review_count')
  final int reviewCount;
  @JsonKey(name: 'seller_id')
  final String sellerId;
  @JsonKey(name: 'seller_name')
  final String? sellerName;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  
  // 추가 필드들
  final bool? isFeatured;
  final bool? isNewProduct;
  final bool? isOnSale;
  @JsonKey(name: 'free_shipping')
  final bool? freeShipping;
  final List<String>? tags;

  const Product({
    required this.id,
    required this.productName,
    required this.description,
    required this.price,
    this.discountPrice,
    this.discountRate,
    required this.stock,
    this.mainImage,
    this.images,
    required this.category,
    this.brand,
    required this.rating,
    required this.reviewCount,
    required this.sellerId,
    this.sellerName,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.isFeatured,
    this.isNewProduct,
    this.isOnSale,
    this.freeShipping,
    this.tags,
  });

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);
  Map<String, dynamic> toJson() => _$ProductToJson(this);

  // 유용한 getter들
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  
  double get finalPrice => discountPrice ?? price;
  
  bool get isInStock => stock > 0;
  
  String get formattedPrice => '${price.toStringAsFixed(0)}원';
  
  String get formattedFinalPrice => '${finalPrice.toStringAsFixed(0)}원';
  
  String? get formattedDiscountRate {
    if (discountRate != null) {
      return '${discountRate!.toStringAsFixed(0)}%';
    }
    return null;
  }

  String get ratingString => rating.toStringAsFixed(1);
  
  String get reviewCountString => reviewCount > 999 
    ? '${(reviewCount / 1000).toStringAsFixed(1)}k' 
    : reviewCount.toString();
    
  // 상품 상태 확인
  bool get isAvailable => isActive && isInStock;
  
  Product copyWith({
    String? id,
    String? productName,
    String? description,
    double? price,
    double? discountPrice,
    double? discountRate,
    int? stock,
    String? mainImage,
    List<String>? images,
    String? category,
    String? brand,
    double? rating,
    int? reviewCount,
    String? sellerId,
    String? sellerName,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFeatured,
    bool? isNewProduct,
    bool? isOnSale,
    bool? freeShipping,
    List<String>? tags,
  }) {
    return Product(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      description: description ?? this.description,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      discountRate: discountRate ?? this.discountRate,
      stock: stock ?? this.stock,
      mainImage: mainImage ?? this.mainImage,
      images: images ?? this.images,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFeatured: isFeatured ?? this.isFeatured,
      isNewProduct: isNewProduct ?? this.isNewProduct,
      isOnSale: isOnSale ?? this.isOnSale,
      freeShipping: freeShipping ?? this.freeShipping,
      tags: tags ?? this.tags,
    );
  }
}

// API 응답 모델들
@JsonSerializable()
class ProductListResponse {
  final bool success;
  final ProductListData data;
  final String? message;

  const ProductListResponse({
    required this.success,
    required this.data,
    this.message,
  });

  factory ProductListResponse.fromJson(Map<String, dynamic> json) => 
      _$ProductListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ProductListResponseToJson(this);
}

@JsonSerializable()
class ProductListData {
  final List<Product> products;
  final Pagination? pagination;
  final Map<String, dynamic>? filters;

  const ProductListData({
    required this.products,
    this.pagination,
    this.filters,
  });

  factory ProductListData.fromJson(Map<String, dynamic> json) => 
      _$ProductListDataFromJson(json);
  Map<String, dynamic> toJson() => _$ProductListDataToJson(this);
}

@JsonSerializable()
class Pagination {
  @JsonKey(name: 'current_page')
  final int currentPage;
  @JsonKey(name: 'total_pages')
  final int totalPages;
  @JsonKey(name: 'total_items')
  final int totalItems;
  @JsonKey(name: 'items_per_page')
  final int itemsPerPage;
  @JsonKey(name: 'has_next')
  final bool hasNext;
  @JsonKey(name: 'has_prev')
  final bool hasPrev;

  const Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNext,
    required this.hasPrev,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => 
      _$PaginationFromJson(json);
  Map<String, dynamic> toJson() => _$PaginationToJson(this);
}

// 단일 상품 응답
@JsonSerializable()
class ProductResponse {
  final bool success;
  final Product data;
  final String? message;

  const ProductResponse({
    required this.success,
    required this.data,
    this.message,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) => 
      _$ProductResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ProductResponseToJson(this);
}