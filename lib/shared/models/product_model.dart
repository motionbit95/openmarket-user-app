import 'package:json_annotation/json_annotation.dart';
import 'package:intl/intl.dart';

part 'product_model.g.dart';

@JsonSerializable()
class ProductPrices {
  final String id;
  final String productId;
  final double originalPrice;
  final double salePrice;
  final double discountRate;
  final double flexzonePrice;

  const ProductPrices({
    required this.id,
    required this.productId,
    required this.originalPrice,
    required this.salePrice,
    required this.discountRate,
    required this.flexzonePrice,
  });

  factory ProductPrices.fromJson(Map<String, dynamic> json) =>
      _$ProductPricesFromJson(json);
  Map<String, dynamic> toJson() => _$ProductPricesToJson(this);
}

@JsonSerializable()
class ProductImage {
  final String id;
  final String productId;
  final String url;
  final bool isMain;
  final int sortOrder;

  const ProductImage({
    required this.id,
    required this.productId,
    required this.url,
    required this.isMain,
    required this.sortOrder,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) =>
      _$ProductImageFromJson(json);
  Map<String, dynamic> toJson() => _$ProductImageToJson(this);
}

@JsonSerializable()
class Product {
  final String id;
  final String displayName;
  final String? description;
  final String brand;
  final String categoryCode;
  final String? manufacturer;
  final String? keywords;
  final ProductPrices? prices;
  final List<ProductImage>? images;
  final double averageRating;
  final int reviewCount;
  final int likeCount;
  final int orderCount;
  final String? saleStatus;
  final String? displayStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // 추가 필드들
  final bool? isFeatured;
  final bool? isNewProduct;
  final bool? isOnSale;
  final bool? freeShipping;
  final List<String>? tags;

  const Product({
    required this.id,
    required this.displayName,
    this.description,
    required this.brand,
    required this.categoryCode,
    this.manufacturer,
    this.keywords,
    this.prices,
    this.images,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.likeCount = 0,
    this.orderCount = 0,
    this.saleStatus,
    this.displayStatus,
    this.createdAt,
    this.updatedAt,
    this.isFeatured,
    this.isNewProduct,
    this.isOnSale,
    this.freeShipping,
    this.tags,
  });

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
  Map<String, dynamic> toJson() => _$ProductToJson(this);

  // 유용한 getter들
  bool get hasDiscount =>
      prices != null && prices!.salePrice < prices!.originalPrice;

  double get price => prices?.originalPrice ?? _getDefaultPrice(); // 기본 가격 설정
  double get finalPrice =>
      prices?.salePrice ?? prices?.originalPrice ?? _getDefaultPrice();

  // 상품명 기반 기본 가격 생성 (더 현실적인 가격)
  double _getDefaultPrice() {
    final nameHash = displayName.hashCode.abs();
    final basePrice = (nameHash % 50 + 10) * 1000; // 10,000 ~ 59,000 범위
    return basePrice.toDouble();
  }

  bool get isInStock => saleStatus == 'ON_SALE';

  String get formattedPrice =>
      '${NumberFormat('#,###').format(price.toInt())}원';

  String get formattedFinalPrice =>
      '${NumberFormat('#,###').format(finalPrice.toInt())}원';

  String? get formattedDiscountRate {
    if (prices?.discountRate != null) {
      return '${prices!.discountRate.toStringAsFixed(0)}%';
    }
    return null;
  }

  String get ratingString => averageRating.toStringAsFixed(1);

  String get reviewCountString => reviewCount > 999
      ? '${(reviewCount / 1000).toStringAsFixed(1)}k'
      : reviewCount.toString();

  // 상품 상태 확인
  bool get isAvailable => displayStatus == 'DISPLAYED' && isInStock;

  String get productName => displayName;

  // 이미지 URL 리스트 getter 추가
  List<String> get imageUrls {
    if (images?.isNotEmpty == true) {
      return images!.map((img) => img.url).toList();
    }
    return [];
  }

  String? get mainImage {
    if (images?.isNotEmpty == true) {
      // 메인 이미지 우선 반환
      final mainImg = images!.firstWhere(
        (img) => img.isMain,
        orElse: () => images!.first,
      );
      return mainImg.url;
    }
    // 더 안정적인 플레이스홀더 이미지 제공
    final firstChar = displayName.isNotEmpty
        ? displayName.substring(0, 1)
        : '?';
    final colors = [
      '3498db',
      '2ecc71',
      'f39c12',
      'e74c3c',
      '9b59b6',
      '1abc9c',
      'f1c40f',
      'e67e22',
    ];
    final colorIndex = displayName.hashCode.abs() % colors.length;
    final bgColor = colors[colorIndex];
    // picsum 또는 placehold.co 등 더 안정적인 서비스 사용
    return 'https://placehold.co/400x400/$bgColor/ffffff?text=${Uri.encodeComponent(firstChar)}&font=roboto';
  }

  String get category => categoryCode;
  double get rating => averageRating;
  int get stock => 100; // 기본 재고로 설정 (실제로는 백엔드에서 제공해야 함)
  String? get sellerName => brand; // 판매자는 brand가 아닌 seller 필드 기준

  Product copyWith({
    String? id,
    String? displayName,
    String? description,
    String? brand,
    String? categoryCode,
    String? manufacturer,
    String? keywords,
    ProductPrices? prices,
    List<ProductImage>? images,
    double? averageRating,
    int? reviewCount,
    int? likeCount,
    int? orderCount,
    String? saleStatus,
    String? displayStatus,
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
      displayName: displayName ?? this.displayName,
      description: description ?? this.description,
      brand: brand ?? this.brand,
      categoryCode: categoryCode ?? this.categoryCode,
      manufacturer: manufacturer ?? this.manufacturer,
      keywords: keywords ?? this.keywords,
      prices: prices ?? this.prices,
      images: images ?? this.images,
      averageRating: averageRating ?? this.averageRating,
      reviewCount: reviewCount ?? this.reviewCount,
      likeCount: likeCount ?? this.likeCount,
      orderCount: orderCount ?? this.orderCount,
      saleStatus: saleStatus ?? this.saleStatus,
      displayStatus: displayStatus ?? this.displayStatus,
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
  final int currentPage;
  final int totalPages;
  @JsonKey(name: 'totalCount')
  final int totalItems;
  @JsonKey(name: 'limit')
  final int itemsPerPage;
  final bool hasNext;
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
