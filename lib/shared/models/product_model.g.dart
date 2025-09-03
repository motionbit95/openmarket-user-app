// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductPrices _$ProductPricesFromJson(Map<String, dynamic> json) =>
    ProductPrices(
      id: json['id'] as String,
      productId: json['productId'] as String,
      originalPrice: (json['originalPrice'] as num).toDouble(),
      salePrice: (json['salePrice'] as num).toDouble(),
      discountRate: (json['discountRate'] as num).toDouble(),
      flexzonePrice: (json['flexzonePrice'] as num).toDouble(),
    );

Map<String, dynamic> _$ProductPricesToJson(ProductPrices instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'originalPrice': instance.originalPrice,
      'salePrice': instance.salePrice,
      'discountRate': instance.discountRate,
      'flexzonePrice': instance.flexzonePrice,
    };

Product _$ProductFromJson(Map<String, dynamic> json) => Product(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      description: json['description'] as String?,
      brand: json['brand'] as String,
      categoryCode: json['categoryCode'] as String,
      manufacturer: json['manufacturer'] as String?,
      keywords: json['keywords'] as String?,
      prices: json['prices'] == null
          ? null
          : ProductPrices.fromJson(json['prices'] as Map<String, dynamic>),
      images:
          (json['images'] as List<dynamic>?)?.map((e) => e as String).toList(),
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      orderCount: (json['orderCount'] as num?)?.toInt() ?? 0,
      saleStatus: json['saleStatus'] as String?,
      displayStatus: json['displayStatus'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      isFeatured: json['isFeatured'] as bool?,
      isNewProduct: json['isNewProduct'] as bool?,
      isOnSale: json['isOnSale'] as bool?,
      freeShipping: json['freeShipping'] as bool?,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );

Map<String, dynamic> _$ProductToJson(Product instance) => <String, dynamic>{
      'id': instance.id,
      'displayName': instance.displayName,
      'description': instance.description,
      'brand': instance.brand,
      'categoryCode': instance.categoryCode,
      'manufacturer': instance.manufacturer,
      'keywords': instance.keywords,
      'prices': instance.prices,
      'images': instance.images,
      'averageRating': instance.averageRating,
      'reviewCount': instance.reviewCount,
      'likeCount': instance.likeCount,
      'orderCount': instance.orderCount,
      'saleStatus': instance.saleStatus,
      'displayStatus': instance.displayStatus,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'isFeatured': instance.isFeatured,
      'isNewProduct': instance.isNewProduct,
      'isOnSale': instance.isOnSale,
      'freeShipping': instance.freeShipping,
      'tags': instance.tags,
    };

ProductListResponse _$ProductListResponseFromJson(Map<String, dynamic> json) =>
    ProductListResponse(
      success: json['success'] as bool,
      data: ProductListData.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$ProductListResponseToJson(
        ProductListResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

ProductListData _$ProductListDataFromJson(Map<String, dynamic> json) =>
    ProductListData(
      products: (json['products'] as List<dynamic>)
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: json['pagination'] == null
          ? null
          : Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
      filters: json['filters'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ProductListDataToJson(ProductListData instance) =>
    <String, dynamic>{
      'products': instance.products,
      'pagination': instance.pagination,
      'filters': instance.filters,
    };

Pagination _$PaginationFromJson(Map<String, dynamic> json) => Pagination(
      currentPage: (json['current_page'] as num).toInt(),
      totalPages: (json['total_pages'] as num).toInt(),
      totalItems: (json['total_items'] as num).toInt(),
      itemsPerPage: (json['items_per_page'] as num).toInt(),
      hasNext: json['has_next'] as bool,
      hasPrev: json['has_prev'] as bool,
    );

Map<String, dynamic> _$PaginationToJson(Pagination instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'total_pages': instance.totalPages,
      'total_items': instance.totalItems,
      'items_per_page': instance.itemsPerPage,
      'has_next': instance.hasNext,
      'has_prev': instance.hasPrev,
    };

ProductResponse _$ProductResponseFromJson(Map<String, dynamic> json) =>
    ProductResponse(
      success: json['success'] as bool,
      data: Product.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$ProductResponseToJson(ProductResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };
