import 'package:flutter/foundation.dart';

import '../../core/network/api_client.dart';
import '../models/product_model.dart';

class ProductService {
  final ApiClient _apiClient;

  ProductService(this._apiClient);

  // 개인화 추천 상품
  Future<List<Product>> getPersonalizedRecommendations({int limit = 10}) async {
    try {
      final response = await _apiClient.dio.get(
        '/recommendations/personalized',
        queryParameters: {'limit': limit},
      );
      
      if (response.data['success'] == true) {
        final List<dynamic> productsJson = response.data['data'];
        return productsJson.map((json) => Product.fromJson(json)).toList();
      }
      
      throw Exception('Failed to load personalized recommendations');
    } catch (e) {
      // API 실패시 빈 리스트 반환
      return [];
    }
  }

  // 인기 상품
  Future<List<Product>> getPopularProducts({int limit = 8}) async {
    try {
      if (kDebugMode) print('Attempting to fetch popular products from API...');
      final response = await _apiClient.dio.get(
        '/recommendations/popular',
        queryParameters: {'limit': limit},
      );
      
      if (kDebugMode) print('API response status: ${response.statusCode}');
      if (kDebugMode) print('API response data: ${response.data}');
      
      if (response.data['success'] == true) {
        final List<dynamic> productsJson = response.data['data'];
        final products = productsJson.map((json) => Product.fromJson(json)).toList();
      if (kDebugMode) print('Successfully loaded ${products.length} popular products from API');
        return products;
      }
      
      throw Exception('Failed to load popular products');
    } catch (e) {
      if (kDebugMode) print('API failed for popular products: $e');
      if (kDebugMode) print('Returning empty list for popular products');
      // API 실패시 빈 리스트 반환
      return [];
    }
  }

  // 연관 상품 추천
  Future<List<Product>> getRelatedProducts(String productId, {int limit = 6}) async {
    try {
      final response = await _apiClient.dio.get(
        '/recommendations/related/$productId',
        queryParameters: {'limit': limit},
      );
      
      if (response.data['success'] == true) {
        final List<dynamic> productsJson = response.data['data'];
        return productsJson.map((json) => Product.fromJson(json)).toList();
      }
      
      throw Exception('Failed to load related products');
    } catch (e) {
      throw Exception('Error fetching related products: $e');
    }
  }

  // 상품 검색
  Future<ProductListResponse> searchProducts({
    String? query,
    String? category,
    String? brand,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool? freeShippingOnly,
    bool? discountOnly,
    String sortBy = 'latest',
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
        'sortBy': sortBy,
      };
      
      if (query != null) queryParameters['q'] = query;
      if (category != null) queryParameters['category'] = category;
      if (brand != null) queryParameters['brand'] = brand;
      if (minPrice != null) queryParameters['minPrice'] = minPrice;
      if (maxPrice != null) queryParameters['maxPrice'] = maxPrice;
      if (minRating != null) queryParameters['minRating'] = minRating;
      if (freeShippingOnly == true) queryParameters['freeShippingOnly'] = true;
      if (discountOnly == true) queryParameters['discountOnly'] = true;

      final response = await _apiClient.dio.get(
        '/search',
        queryParameters: queryParameters,
      );
      
      return ProductListResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Error searching products: $e');
    }
  }

  // 상품 상세 조회
  Future<Product> getProductById(String productId) async {
    try {
      final response = await _apiClient.dio.get('/products/$productId');
      
      // API가 직접 상품 데이터를 반환하는 경우
      if (response.data is Map<String, dynamic>) {
        return Product.fromJson(response.data);
      }
      
      // success 필드가 있는 경우
      if (response.data['success'] == true) {
        return Product.fromJson(response.data['data']);
      }
      
      throw Exception('Failed to load product details');
    } catch (e) {
      throw Exception('Error fetching product details: $e');
    }
  }

  // 검색어 자동완성
  Future<List<String>> getSearchSuggestions(String query, {int limit = 5}) async {
    try {
      final response = await _apiClient.dio.get(
        '/search/suggestions',
        queryParameters: {
          'q': query,
          'limit': limit,
        },
      );
      
      if (response.data['success'] == true) {
        final List<dynamic> suggestions = response.data['data'];
        return suggestions.cast<String>();
      }
      
      return [];
    } catch (e) {
      // 자동완성은 실패해도 빈 리스트 반환
      return [];
    }
  }

  // 필터 옵션 조회
  Future<Map<String, dynamic>> getFilterOptions() async {
    try {
      final response = await _apiClient.dio.get('/search/filters');
      
      if (response.data['success'] == true) {
        return response.data['data'];
      }
      
      return {};
    } catch (e) {
      return {};
    }
  }

  // 인기 검색어
  Future<List<Map<String, dynamic>>> getPopularSearchTerms({int limit = 10}) async {
    try {
      final response = await _apiClient.dio.get(
        '/search/popular-terms',
        queryParameters: {'limit': limit},
      );
      
      if (response.data['success'] == true) {
        final List<dynamic> terms = response.data['data'];
        return terms.cast<Map<String, dynamic>>();
      }
      
      return [];
    } catch (e) {
      return [];
    }
  }

  // 최근 본 상품 기록
  Future<void> recordRecentlyViewed(String productId) async {
    try {
      await _apiClient.dio.post(
        '/recently-viewed',
        data: {'productId': productId},
      );
    } catch (e) {
      // 최근 본 상품 기록 실패는 조용히 무시
    }
  }

  // 최근 본 상품 목록
  Future<List<Product>> getRecentlyViewedProducts({int limit = 20}) async {
    try {
      final response = await _apiClient.dio.get(
        '/recently-viewed',
        queryParameters: {'limit': limit},
      );
      
      if (response.data['success'] == true) {
        final List<dynamic> items = response.data['data'];
        return items
            .map((item) => Product.fromJson(item['product']))
            .toList();
      }
      
      return [];
    } catch (e) {
      return [];
    }
  }

  // 카테고리별 상품 (검색 API 활용)
  Future<ProductListResponse> getProductsByCategory(
    String category, {
    String sortBy = 'latest',
    int page = 1,
    int limit = 20,
  }) async {
    return searchProducts(
      category: category,
      sortBy: sortBy,
      page: page,
      limit: limit,
    );
  }

  // 브랜드별 상품 (검색 API 활용)
  Future<ProductListResponse> getProductsByBrand(
    String brand, {
    String sortBy = 'latest',
    int page = 1,
    int limit = 20,
  }) async {
    return searchProducts(
      brand: brand,
      sortBy: sortBy,
      page: page,
      limit: limit,
    );
  }

  // 신상품
  Future<List<Product>> getNewProducts({int limit = 10}) async {
    try {
      final response = await _apiClient.dio.get(
        '/search',
        queryParameters: {
          'page': 1,
          'limit': limit,
          'sortBy': 'latest',
        },
      );
      
      if (response.data['success'] == true) {
        final List<dynamic> productsJson = response.data['data']['products'];
        return productsJson.map((json) => Product.fromJson(json)).toList();
      }
      
      throw Exception('Failed to load new products');
    } catch (e) {
      // API 실패시 빈 리스트 반환
      return [];
    }
  }

  // 할인 상품
  Future<List<Product>> getDiscountedProducts({int limit = 10}) async {
    try {
      final response = await _apiClient.dio.get(
        '/search',
        queryParameters: {
          'page': 1,
          'limit': limit,
          'sortBy': 'discount',
        },
      );
      
      if (response.data['success'] == true) {
        final List<dynamic> productsJson = response.data['data']['products'];
        return productsJson.map((json) => Product.fromJson(json)).toList();
      }
      
      throw Exception('Failed to load discounted products');
    } catch (e) {
      // API 실패시 빈 리스트 반환
      return [];
    }
  }

}