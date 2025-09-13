import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/profile/services/wishlist_service.dart';
import '../../features/profile/models/wishlist_model.dart';

// WishlistService Provider
final wishlistServiceProvider = Provider<WishlistService>((ref) {
  return WishlistService();
});

// WishlistProvider (StateNotifier 기반)
final wishlistProvider = StateNotifierProvider<WishlistNotifier, List<WishlistProduct>>((ref) {
  final wishlistService = ref.watch(wishlistServiceProvider);
  return WishlistNotifier(wishlistService);
});

class WishlistNotifier extends StateNotifier<List<WishlistProduct>> {
  final WishlistService _wishlistService;
  Set<String> _wishlistProductIds = {};
  bool _isLoading = false;
  String? _error;

  WishlistNotifier(this._wishlistService) : super([]);

  // Getters
  Set<String> get wishlistProductIds => _wishlistProductIds;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // 특정 상품이 찜목록에 있는지 확인
  bool isProductLiked(String productId) {
    return _wishlistProductIds.contains(productId);
  }

  // 사용자 찜목록 로드
  Future<void> loadWishlist(String userId) async {
    try {
      _isLoading = true;
      _error = null;

      final items = await _wishlistService.getUserWishlist(userId);
      state = items;
      _wishlistProductIds = items.map((item) => item.productId).toSet();
      
      _isLoading = false;
    } catch (error) {
      _error = error.toString();
      _isLoading = false;
    }
  }

  // 찜목록 토글 (추가/제거)
  Future<bool> toggleWishlist({
    required String userId,
    required String productId,
    required String productName,
    required double price,
    String? imageUrl,
    String? categoryName,
  }) async {
    if (isProductLiked(productId)) {
      return await removeFromWishlist(
        userId: userId,
        productId: productId,
      );
    } else {
      return await addToWishlist(
        userId: userId,
        productId: productId,
        productName: productName,
        price: price,
        imageUrl: imageUrl,
        categoryName: categoryName,
      );
    }
  }

  // 찜목록에 상품 추가
  Future<bool> addToWishlist({
    required String userId,
    required String productId,
    required String productName,
    required double price,
    String? imageUrl,
    String? categoryName,
  }) async {
    try {
      _error = null;

      // 낙관적 업데이트
      if (!_wishlistProductIds.contains(productId)) {
        final newItem = WishlistProduct(
          productId: productId,
          productName: productName,
          price: price,
          imageUrl: imageUrl ?? '',
          categoryName: categoryName ?? '기타',
          isAvailable: true,
        );
        
        state = [newItem, ...state];
        _wishlistProductIds.add(productId);
      }

      final success = await _wishlistService.addToWishlist(userId, productId);
      
      if (!success) {
        // 실패시 롤백
        state = state.where((item) => item.productId != productId).toList();
        _wishlistProductIds.remove(productId);
      }

      return success;
    } catch (error) {
      // 에러시 롤백
      state = state.where((item) => item.productId != productId).toList();
      _wishlistProductIds.remove(productId);
      _error = error.toString();
      return false;
    }
  }

  // 찜목록에서 상품 제거
  Future<bool> removeFromWishlist({
    required String userId,
    required String productId,
  }) async {
    try {
      _error = null;

      // 낙관적 업데이트
      final originalState = state;
      state = state.where((item) => item.productId != productId).toList();
      _wishlistProductIds.remove(productId);

      final success = await _wishlistService.removeFromWishlist(userId, productId);
      
      if (!success) {
        // 실패시 롤백
        state = originalState;
        _wishlistProductIds.add(productId);
      }

      return success;
    } catch (error) {
      // 에러시 다시 로드
      await loadWishlist(userId);
      _error = error.toString();
      return false;
    }
  }

  // 에러 클리어
  void clearError() {
    _error = null;
  }
}

class WishlistProvider extends ChangeNotifier {
  final WishlistService _wishlistService;

  List<WishlistProduct> _wishlistItems = [];
  Set<String> _wishlistProductIds = {};
  bool _isLoading = false;
  String? _error;

  WishlistProvider(this._wishlistService);

  // Getters
  List<WishlistProduct> get wishlistItems => _wishlistItems;
  Set<String> get wishlistProductIds => _wishlistProductIds;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // 특정 상품이 찜목록에 있는지 확인
  bool isProductLiked(String productId) {
    return _wishlistProductIds.contains(productId);
  }

  // 사용자 찜목록 로드
  Future<void> loadWishlist(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      final items = await _wishlistService.getUserWishlist(userId);
      _wishlistItems = items;
      _wishlistProductIds = items.map((item) => item.productId).toSet();
      
      _setLoading(false);
      notifyListeners();
    } catch (error) {
      _setError(error.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  // 찜목록에 상품 추가
  Future<bool> addToWishlist({
    required String userId,
    required String productId,
    required String productName,
    required double price,
    String? imageUrl,
    String? categoryName,
  }) async {
    try {
      _setError(null);

      // 낙관적 업데이트
      if (!_wishlistProductIds.contains(productId)) {
        final newItem = WishlistProduct(
          productId: productId,
          productName: productName,
          price: price,
          imageUrl: imageUrl ?? '',
          categoryName: categoryName ?? '기타',
          isAvailable: true,
        );
        
        _wishlistItems.insert(0, newItem);
        _wishlistProductIds.add(productId);
        notifyListeners();
      }

      final success = await _wishlistService.addToWishlist(userId, productId);
      
      if (!success) {
        // 실패시 롤백
        _wishlistItems.removeWhere((item) => item.productId == productId);
        _wishlistProductIds.remove(productId);
        notifyListeners();
      }

      return success;
    } catch (error) {
      // 에러시 롤백
      _wishlistItems.removeWhere((item) => item.productId == productId);
      _wishlistProductIds.remove(productId);
      _setError(error.toString());
      notifyListeners();
      return false;
    }
  }

  // 찜목록에서 상품 제거
  Future<bool> removeFromWishlist({
    required String userId,
    required String productId,
  }) async {
    try {
      _setError(null);

      // 낙관적 업데이트
      final removedItem = _wishlistItems.firstWhere(
        (item) => item.productId == productId,
        orElse: () => WishlistProduct(
          productId: productId,
          productName: '',
          price: 0,
          imageUrl: '',
          categoryName: '',
          isAvailable: true,
        ),
      );
      
      _wishlistItems.removeWhere((item) => item.productId == productId);
      _wishlistProductIds.remove(productId);
      notifyListeners();

      final success = await _wishlistService.removeFromWishlist(userId, productId);
      
      if (!success) {
        // 실패시 롤백
        _wishlistItems.insert(0, removedItem);
        _wishlistProductIds.add(productId);
        notifyListeners();
      }

      return success;
    } catch (error) {
      // 에러시 다시 로드
      await loadWishlist(userId);
      _setError(error.toString());
      notifyListeners();
      return false;
    }
  }

  // 찜목록 토글 (추가/제거)
  Future<bool> toggleWishlist({
    required String userId,
    required String productId,
    required String productName,
    required double price,
    String? imageUrl,
    String? categoryName,
  }) async {
    if (isProductLiked(productId)) {
      return await removeFromWishlist(
        userId: userId,
        productId: productId,
      );
    } else {
      return await addToWishlist(
        userId: userId,
        productId: productId,
        productName: productName,
        price: price,
        imageUrl: imageUrl,
        categoryName: categoryName,
      );
    }
  }

  // 에러 클리어
  void clearError() {
    _setError(null);
    notifyListeners();
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  void _setError(String? error) {
    _error = error;
  }
}