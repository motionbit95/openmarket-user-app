import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';
import '../../core/network/api_client.dart';

// Product Service Provider
final productServiceProvider = Provider<ProductService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ProductService(apiClient);
});

// API Client Provider (이미 auth_provider.dart에 있지만 여기서도 정의)
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

// 상품 상태 관리
class ProductState {
  final List<Product> personalizedProducts;
  final List<Product> popularProducts;
  final List<Product> newProducts;
  final List<Product> discountedProducts;
  final bool isLoadingPersonalized;
  final bool isLoadingPopular;
  final bool isLoadingNew;
  final bool isLoadingDiscounted;
  final String? error;

  const ProductState({
    this.personalizedProducts = const [],
    this.popularProducts = const [],
    this.newProducts = const [],
    this.discountedProducts = const [],
    this.isLoadingPersonalized = false,
    this.isLoadingPopular = false,
    this.isLoadingNew = false,
    this.isLoadingDiscounted = false,
    this.error,
  });

  ProductState copyWith({
    List<Product>? personalizedProducts,
    List<Product>? popularProducts,
    List<Product>? newProducts,
    List<Product>? discountedProducts,
    bool? isLoadingPersonalized,
    bool? isLoadingPopular,
    bool? isLoadingNew,
    bool? isLoadingDiscounted,
    String? error,
  }) {
    return ProductState(
      personalizedProducts: personalizedProducts ?? this.personalizedProducts,
      popularProducts: popularProducts ?? this.popularProducts,
      newProducts: newProducts ?? this.newProducts,
      discountedProducts: discountedProducts ?? this.discountedProducts,
      isLoadingPersonalized: isLoadingPersonalized ?? this.isLoadingPersonalized,
      isLoadingPopular: isLoadingPopular ?? this.isLoadingPopular,
      isLoadingNew: isLoadingNew ?? this.isLoadingNew,
      isLoadingDiscounted: isLoadingDiscounted ?? this.isLoadingDiscounted,
      error: error,
    );
  }
}

// Product Notifier
class ProductNotifier extends StateNotifier<ProductState> {
  final ProductService _productService;

  ProductNotifier(this._productService) : super(const ProductState());

  // 개인화 추천 상품 로드
  Future<void> loadPersonalizedProducts() async {
    try {
      state = state.copyWith(isLoadingPersonalized: true, error: null);
      
      final products = await _productService.getPersonalizedRecommendations();
      final availableProducts = products.where((product) => product.isAvailable).toList();
      
      state = state.copyWith(
        personalizedProducts: availableProducts,
        isLoadingPersonalized: false,
      );
    } catch (e) {
      // 개인화 추천 실패시 인기 상품으로 대체 (로그인 없어도 표시)
      try {
        final fallbackProducts = await _productService.getPopularProducts();
        final availableFallbackProducts = fallbackProducts.where((product) => product.isAvailable).toList();
        state = state.copyWith(
          personalizedProducts: availableFallbackProducts,
          isLoadingPersonalized: false,
        );
      } catch (fallbackError) {
        state = state.copyWith(
          isLoadingPersonalized: false,
          personalizedProducts: [],
          error: e.toString(),
        );
      }
    }
  }

  // 인기 상품 로드
  Future<void> loadPopularProducts() async {
    try {
      state = state.copyWith(isLoadingPopular: true, error: null);
      
      final products = await _productService.getPopularProducts();
      final availableProducts = products.where((product) => product.isAvailable).toList();
      
      state = state.copyWith(
        popularProducts: availableProducts,
        isLoadingPopular: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingPopular: false,
        error: e.toString(),
      );
    }
  }

  // 신상품 로드
  Future<void> loadNewProducts() async {
    try {
      state = state.copyWith(isLoadingNew: true, error: null);
      
      final products = await _productService.getNewProducts();
      final availableProducts = products.where((product) => product.isAvailable).toList();
      
      state = state.copyWith(
        newProducts: availableProducts,
        isLoadingNew: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingNew: false,
        error: e.toString(),
      );
    }
  }

  // 할인 상품 로드
  Future<void> loadDiscountedProducts() async {
    try {
      state = state.copyWith(isLoadingDiscounted: true, error: null);
      
      final products = await _productService.getDiscountedProducts();
      final availableProducts = products.where((product) => product.isAvailable).toList();
      
      state = state.copyWith(
        discountedProducts: availableProducts,
        isLoadingDiscounted: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingDiscounted: false,
        error: e.toString(),
      );
    }
  }

  // 모든 홈 화면 데이터 로드
  Future<void> loadHomeProducts() async {
    await Future.wait([
      loadPersonalizedProducts(),
      loadPopularProducts(),
      loadNewProducts(),
      loadDiscountedProducts(),
    ]);
  }

  // 에러 클리어
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Product Provider
final productProvider = StateNotifierProvider<ProductNotifier, ProductState>((ref) {
  final productService = ref.watch(productServiceProvider);
  return ProductNotifier(productService);
});

// 편의 Providers
final personalizedProductsProvider = Provider<List<Product>>((ref) {
  return ref.watch(productProvider).personalizedProducts;
});

final popularProductsProvider = Provider<List<Product>>((ref) {
  return ref.watch(productProvider).popularProducts;
});

final newProductsProvider = Provider<List<Product>>((ref) {
  return ref.watch(productProvider).newProducts;
});

final discountedProductsProvider = Provider<List<Product>>((ref) {
  return ref.watch(productProvider).discountedProducts;
});

final isLoadingAnyProductProvider = Provider<bool>((ref) {
  final state = ref.watch(productProvider);
  return state.isLoadingPersonalized || 
         state.isLoadingPopular || 
         state.isLoadingNew || 
         state.isLoadingDiscounted;
});

// 검색 관련 Provider
final searchStateProvider = StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  final productService = ref.watch(productServiceProvider);
  return SearchNotifier(productService);
});

// 검색 상태
class SearchState {
  final List<Product> searchResults;
  final Pagination? pagination;
  final bool isLoading;
  final bool hasMore;
  final String? error;
  final String? currentQuery;
  final String? currentCategory;
  final String? currentBrand;
  final double? minPrice;
  final double? maxPrice;
  final String sortBy;
  final Map<String, dynamic>? filters;

  const SearchState({
    this.searchResults = const [],
    this.pagination,
    this.isLoading = false,
    this.hasMore = true,
    this.error,
    this.currentQuery,
    this.currentCategory,
    this.currentBrand,
    this.minPrice,
    this.maxPrice,
    this.sortBy = 'latest',
    this.filters,
  });

  SearchState copyWith({
    List<Product>? searchResults,
    Pagination? pagination,
    bool? isLoading,
    bool? hasMore,
    String? error,
    String? currentQuery,
    String? currentCategory,
    String? currentBrand,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
    Map<String, dynamic>? filters,
  }) {
    return SearchState(
      searchResults: searchResults ?? this.searchResults,
      pagination: pagination ?? this.pagination,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      currentQuery: currentQuery ?? this.currentQuery,
      currentCategory: currentCategory ?? this.currentCategory,
      currentBrand: currentBrand ?? this.currentBrand,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      sortBy: sortBy ?? this.sortBy,
      filters: filters ?? this.filters,
    );
  }
}

// 검색 Notifier
class SearchNotifier extends StateNotifier<SearchState> {
  final ProductService _productService;

  SearchNotifier(this._productService) : super(const SearchState());

  // 검색 실행
  Future<void> searchProducts({
    String? query,
    String? category,
    String? brand,
    double? minPrice,
    double? maxPrice,
    String sortBy = 'latest',
    bool isNewSearch = true,
  }) async {
    try {
      if (isNewSearch) {
        state = state.copyWith(
          isLoading: true,
          error: null,
          currentQuery: query,
          currentCategory: category,
          currentBrand: brand,
          minPrice: minPrice,
          maxPrice: maxPrice,
          sortBy: sortBy,
          searchResults: [],
        );
      } else {
        state = state.copyWith(isLoading: true, error: null);
      }

      final int page = isNewSearch ? 1 : (state.pagination?.currentPage ?? 0) + 1;
      
      final response = await _productService.searchProducts(
        query: query?.isNotEmpty == true ? query : null,
        category: category,
        brand: brand,
        minPrice: minPrice,
        maxPrice: maxPrice,
        sortBy: sortBy,
        page: page,
      );

      final availableProducts = response.data.products.where((product) => product.isAvailable).toList();
      final List<Product> newProducts = isNewSearch 
          ? availableProducts
          : [...state.searchResults, ...availableProducts];

      state = state.copyWith(
        searchResults: newProducts,
        pagination: response.data.pagination,
        hasMore: response.data.pagination?.hasNext ?? false,
        isLoading: false,
        filters: response.data.filters,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // 더 많은 결과 로드 (무한 스크롤)
  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoading) return;
    
    await searchProducts(
      query: state.currentQuery,
      category: state.currentCategory,
      brand: state.currentBrand,
      minPrice: state.minPrice,
      maxPrice: state.maxPrice,
      sortBy: state.sortBy,
      isNewSearch: false,
    );
  }

  // 정렬 변경
  Future<void> changeSort(String sortBy) async {
    if (state.sortBy == sortBy || state.isLoading) return;
    
    await searchProducts(
      query: state.currentQuery,
      category: state.currentCategory,
      brand: state.currentBrand,
      minPrice: state.minPrice,
      maxPrice: state.maxPrice,
      sortBy: sortBy,
      isNewSearch: true,
    );
  }

  // 필터 적용
  Future<void> applyFilters({
    String? brand,
    double? minPrice,
    double? maxPrice,
  }) async {
    await searchProducts(
      query: state.currentQuery,
      category: state.currentCategory,
      brand: brand,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sortBy: state.sortBy,
      isNewSearch: true,
    );
  }

  // 검색 결과 클리어
  void clearSearch() {
    state = const SearchState();
  }
}

// 단일 상품 상세 Provider
final productDetailProvider = FutureProviderFamily<Product, String>((ref, productId) async {
  final productService = ref.watch(productServiceProvider);
  return productService.getProductById(productId);
});

// 연관 상품 Provider
final relatedProductsProvider = FutureProviderFamily<List<Product>, String>((ref, productId) async {
  final productService = ref.watch(productServiceProvider);
  return productService.getRelatedProducts(productId);
});

// 검색어 자동완성 Provider
final searchSuggestionsProvider = FutureProviderFamily<List<String>, String>((ref, query) async {
  if (query.length < 2) return [];
  
  final productService = ref.watch(productServiceProvider);
  return productService.getSearchSuggestions(query);
});

// 최근 본 상품 Provider
final recentlyViewedProductsProvider = FutureProvider<List<Product>>((ref) async {
  final productService = ref.watch(productServiceProvider);
  return productService.getRecentlyViewedProducts();
});