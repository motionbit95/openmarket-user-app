import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_model.dart';
import '../services/cart_service.dart';
import 'product_provider.dart'; // apiClientProvider를 import

// CartService Provider
final cartServiceProvider = Provider<CartService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return CartService(apiClient);
});

// CartProvider (StateNotifier 기반)
final cartProvider = StateNotifierProvider<CartNotifier, Cart>((ref) {
  final cartService = ref.watch(cartServiceProvider);
  return CartNotifier(cartService);
});

class CartNotifier extends StateNotifier<Cart> {
  final CartService _cartService;
  List<String> _selectedItemIds = [];
  bool _isLoading = false;
  String? _error;

  CartNotifier(this._cartService) : super(const Cart()) {
    loadCartItems();
  }

  // Getters
  List<String> get selectedItemIds => _selectedItemIds;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<CartItem> get selectedItems {
    return state.items
        .where((item) => _selectedItemIds.contains(item.id))
        .toList();
  }

  // 장바구니 아이템 로드
  Future<void> loadCartItems() async {
    try {
      _isLoading = true;
      _error = null;

      final cart = await _cartService.getLocalCart();
      state = cart;
      _isLoading = false;
    } catch (error) {
      _error = error.toString();
      _isLoading = false;
    }
  }

  // 장바구니에 상품 추가
  Future<void> addToCart({
    required product,
    int quantity = 1,
    String? skuId,
    Map<String, dynamic>? options,
  }) async {
    try {
      _error = null;

      final updatedCart = await _cartService.addToCart(
        product: product,
        quantity: quantity,
        skuId: skuId,
        options: options,
      );

      state = updatedCart;
    } catch (error) {
      _error = error.toString();
      rethrow;
    }
  }

  // 아이템 제거
  Future<void> removeItem(String itemId) async {
    try {
      final updatedCart = await _cartService.removeFromCart(itemId: itemId);
      state = updatedCart;
      _selectedItemIds.remove(itemId);
      _error = null;
    } catch (error) {
      _error = error.toString();
      rethrow;
    }
  }
}

class CartProvider extends ChangeNotifier {
  final CartService _cartService;

  Cart _cart = const Cart();
  List<String> _selectedItemIds = [];
  bool _isLoading = false;
  String? _error;

  CartProvider(this._cartService);

  // Getters
  Cart get cart => _cart;
  List<String> get selectedItemIds => _selectedItemIds;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<CartItem> get selectedItems {
    return _cart.items
        .where((item) => _selectedItemIds.contains(item.id))
        .toList();
  }

  bool get isAllSelected {
    return _cart.items.isNotEmpty &&
        _selectedItemIds.length == _cart.items.length;
  }

  CartSummary get summary {
    final selected = selectedItems;

    final totalItems = selected.length;
    final totalQuantity = selected.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );
    final subtotal = selected.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    );
    final totalDiscount = selected.fold<double>(
      0,
      (sum, item) => sum + item.totalDiscount,
    );

    // 무료배송 조건 (50,000원 이상)
    final freeShippingThreshold = 50000.0;
    final shippingFee = subtotal >= freeShippingThreshold ? 0.0 : 3000.0;

    final finalTotal = subtotal + shippingFee;

    final hasUnavailableItems = selected.any((item) => item.isOutOfStock);

    return CartSummary(
      totalItems: totalItems,
      totalQuantity: totalQuantity,
      subtotal: subtotal,
      totalDiscount: totalDiscount,
      shippingFee: shippingFee,
      finalTotal: finalTotal,
      hasUnavailableItems: hasUnavailableItems,
    );
  }

  // 장바구니 아이템 로드
  Future<void> loadCartItems() async {
    try {
      _setLoading(true);
      _setError(null);

      // 로컬 장바구니 먼저 로드
      final localCart = await _cartService.getLocalCart();

      // 서버 장바구니 시도
      Cart cart;
      try {
        cart = await _cartService.getServerCart();

        // 로컬에 아이템이 있고 서버가 비어있다면 로컬 유지
        if (localCart.items.isNotEmpty && cart.items.isEmpty) {
          cart = localCart;
        }
      } catch (e) {
        // 서버 실패시 로컬 장바구니 사용
        cart = localCart;
      }

      _cart = cart;
      _setLoading(false);
      notifyListeners();
    } catch (error) {
      _setError(error.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  // 장바구니에 상품 추가
  Future<void> addToCart({
    required product,
    int quantity = 1,
    String? skuId,
    Map<String, dynamic>? options,
  }) async {
    try {
      _setError(null);

      final updatedCart = await _cartService.addToCart(
        product: product,
        quantity: quantity,
        skuId: skuId,
        options: options,
      );

      _cart = updatedCart;
      notifyListeners();
    } catch (error) {
      _setError(error.toString());
      notifyListeners();
      rethrow;
    }
  }

  // 아이템 선택/해제
  void toggleItemSelection(String itemId) {
    if (_selectedItemIds.contains(itemId)) {
      _selectedItemIds.remove(itemId);
    } else {
      _selectedItemIds.add(itemId);
    }
    notifyListeners();
  }

  // 전체 선택/해제
  void toggleSelectAll() {
    if (isAllSelected) {
      _selectedItemIds.clear();
    } else {
      _selectedItemIds = _cart.items.map((item) => item.id).toList();
    }
    notifyListeners();
  }

  // 특정 아이템들 선택
  void selectItems(List<String> itemIds) {
    _selectedItemIds = itemIds;
    notifyListeners();
  }

  // 모든 선택 해제
  void clearSelection() {
    _selectedItemIds.clear();
    notifyListeners();
  }

  // 수량 변경
  Future<void> updateItemQuantity({
    required String itemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      await removeItem(itemId);
      return;
    }

    try {
      // 낙관적 업데이트
      final currentItems = _cart.items;
      final itemIndex = currentItems.indexWhere((item) => item.id == itemId);

      if (itemIndex != -1) {
        final updatedItems = [...currentItems];
        updatedItems[itemIndex] = updatedItems[itemIndex].copyWith(
          quantity: quantity,
          updatedAt: DateTime.now(),
        );
        _cart = _cart.copyWith(items: updatedItems);
        notifyListeners();
      }

      final updatedCart = await _cartService.updateQuantity(
        itemId: itemId,
        quantity: quantity,
      );

      _cart = updatedCart;
      _setError(null);
      notifyListeners();
    } catch (error) {
      // 에러 시 롤백
      await loadCartItems();
      _setError(error.toString());
      notifyListeners();
      rethrow;
    }
  }

  // 아이템 제거
  Future<void> removeItem(String itemId) async {
    try {
      // 낙관적 업데이트
      final updatedItems = _cart.items
          .where((item) => item.id != itemId)
          .toList();
      final updatedSelectedIds = _selectedItemIds
          .where((id) => id != itemId)
          .toList();

      _cart = _cart.copyWith(items: updatedItems);
      _selectedItemIds = updatedSelectedIds;
      notifyListeners();

      final updatedCart = await _cartService.removeFromCart(itemId: itemId);

      _cart = updatedCart;
      _selectedItemIds = updatedSelectedIds;
      _setError(null);
      notifyListeners();
    } catch (error) {
      // 에러 시 롤백
      await loadCartItems();
      _setError(error.toString());
      notifyListeners();
      rethrow;
    }
  }

  // 선택된 아이템들 제거
  Future<void> removeSelectedItems() async {
    try {
      final selectedIds = [..._selectedItemIds];

      if (selectedIds.isEmpty) return;

      // 낙관적 업데이트
      final updatedItems = _cart.items
          .where((item) => !selectedIds.contains(item.id))
          .toList();
      _cart = _cart.copyWith(items: updatedItems);
      _selectedItemIds.clear();
      notifyListeners();

      // 각 아이템을 개별적으로 삭제 (bulk API가 없는 경우)
      for (final itemId in selectedIds) {
        await _cartService.removeFromCart(itemId: itemId);
      }

      // 최종 장바구니 상태 로드
      await loadCartItems();
      _selectedItemIds.clear();
      notifyListeners();
    } catch (error) {
      // 에러 시 롤백
      await loadCartItems();
      _setError(error.toString());
      notifyListeners();
      rethrow;
    }
  }

  // 에러 클리어
  void clearError() {
    _setError(null);
    notifyListeners();
  }

  // 장바구니 비우기
  Future<void> clearCart() async {
    try {
      await _cartService.clearCart();
      _cart = const Cart();
      _selectedItemIds.clear();
      notifyListeners();
    } catch (error) {
      _setError(error.toString());
      notifyListeners();
      rethrow;
    }
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  void _setError(String? error) {
    _error = error;
  }
}
