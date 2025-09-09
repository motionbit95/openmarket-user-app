import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/cart_model.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/services/cart_service.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/providers/product_provider.dart' show apiClientProvider;

// 장바구니 상태
class CartState {
  final List<CartItem> items;
  final List<String> selectedItemIds;
  final bool isLoading;
  final String? error;

  const CartState({
    this.items = const [],
    this.selectedItemIds = const [],
    this.isLoading = false,
    this.error,
  });

  CartState copyWith({
    List<CartItem>? items,
    List<String>? selectedItemIds,
    bool? isLoading,
    String? error,
  }) {
    return CartState(
      items: items ?? this.items,
      selectedItemIds: selectedItemIds ?? this.selectedItemIds,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  // 선택된 아이템들
  List<CartItem> get selectedItems {
    return items.where((item) => selectedItemIds.contains(item.id)).toList();
  }

  // 모든 아이템이 선택되었는지
  bool get isAllSelected {
    return items.isNotEmpty && selectedItemIds.length == items.length;
  }

  // 장바구니 요약 정보 (선택된 아이템만)
  CartSummary get summary {
    final selected = selectedItems;
    
    final totalItems = selected.length;
    final totalQuantity = selected.fold<int>(0, (sum, item) => sum + item.quantity);
    final subtotal = selected.fold<double>(0, (sum, item) => sum + item.totalPrice);
    final totalDiscount = selected.fold<double>(0, (sum, item) => sum + item.totalDiscount);
    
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

  // 전체 장바구니 요약 정보 (모든 아이템)
  CartSummary get totalSummary {
    final totalItems = items.length;
    final totalQuantity = items.fold<int>(0, (sum, item) => sum + item.quantity);
    final subtotal = items.fold<double>(0, (sum, item) => sum + item.totalPrice);
    final totalDiscount = items.fold<double>(0, (sum, item) => sum + item.totalDiscount);
    
    final freeShippingThreshold = 50000.0;
    final shippingFee = subtotal >= freeShippingThreshold ? 0.0 : 3000.0;
    
    final finalTotal = subtotal + shippingFee;
    
    final hasUnavailableItems = items.any((item) => item.isOutOfStock);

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
}

// Cart Service Provider
final cartServiceProvider = Provider<CartService>((ref) {
  final apiClient = ref.read(apiClientProvider);
  return CartService(apiClient);
});

// 장바구니 Notifier
class CartNotifier extends StateNotifier<CartState> {
  final CartService _cartService;

  CartNotifier(this._cartService) : super(const CartState());

  // 장바구니 아이템 로드
  Future<void> loadCartItems() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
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
      
      state = state.copyWith(
        items: cart.items,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: error.toString(),
      );
    }
  }

  // 로그인 시 장바구니 병합
  Future<void> mergeCartsOnLogin() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      // 로컬 장바구니와 서버 장바구니를 병합
      final localCart = await _cartService.getLocalCart();
      
      if (localCart.items.isNotEmpty) {
        // 로컬 장바구니에 아이템이 있다면 서버에 동기화
        for (final item in localCart.items) {
          if (item.product != null) {
            await _cartService.addToCart(
              product: item.product!,
              quantity: item.quantity,
              skuId: item.skuId,
            );
          }
        }
      }
      
      // 병합 후 장바구니 새로고침
      await loadCartItems();
    } catch (error) {
      // 병합 실패시 로컬 장바구니 유지
      await loadCartItems();
    }
  }

  // 장바구니에 상품 추가 (Product 객체와 옵션 지원)
  Future<void> addToCart({
    required Product product,
    int quantity = 1,
    String? skuId,
    Map<String, dynamic>? options,
  }) async {
    try {
      final updatedCart = await _cartService.addToCart(
        product: product,
        quantity: quantity,
        skuId: skuId,
        options: options,
      );
      
      state = state.copyWith(
        items: updatedCart.items,
        error: null,
      );
    } catch (error) {
      state = state.copyWith(error: error.toString());
      rethrow;
    }
  }

  // 장바구니 아이템 수량 변경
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
      final currentItems = state.items;
      final itemIndex = currentItems.indexWhere((item) => item.id == itemId);
      
      if (itemIndex != -1) {
        final updatedItems = [...currentItems];
        updatedItems[itemIndex] = updatedItems[itemIndex].copyWith(
          quantity: quantity,
          updatedAt: DateTime.now(),
        );
        state = state.copyWith(items: updatedItems);
      }

      final updatedCart = await _cartService.updateQuantity(
        itemId: itemId,
        quantity: quantity,
      );
      
      state = state.copyWith(
        items: updatedCart.items,
        error: null,
      );
    } catch (error) {
      // 에러 시 롤백
      await loadCartItems();
      state = state.copyWith(error: error.toString());
      rethrow;
    }
  }

  // 장바구니 아이템 제거
  Future<void> removeItem(String itemId) async {
    try {
      // 낙관적 업데이트
      final updatedItems = state.items.where((item) => item.id != itemId).toList();
      final updatedSelectedIds = state.selectedItemIds.where((id) => id != itemId).toList();
      
      state = state.copyWith(
        items: updatedItems,
        selectedItemIds: updatedSelectedIds,
      );

      final updatedCart = await _cartService.removeFromCart(itemId: itemId);
      
      state = state.copyWith(
        items: updatedCart.items,
        selectedItemIds: updatedSelectedIds,
        error: null,
      );
    } catch (error) {
      // 에러 시 롤백
      await loadCartItems();
      state = state.copyWith(error: error.toString());
      rethrow;
    }
  }

  // 선택된 아이템들 제거
  Future<void> removeSelectedItems() async {
    try {
      final selectedIds = [...state.selectedItemIds];
      
      if (selectedIds.isEmpty) return;

      // 낙관적 업데이트
      final updatedItems = state.items.where((item) => !selectedIds.contains(item.id)).toList();
      state = state.copyWith(
        items: updatedItems,
        selectedItemIds: [],
      );

      // 각 아이템을 개별적으로 삭제 (bulk API가 없는 경우)
      for (final itemId in selectedIds) {
        await _cartService.removeFromCart(itemId: itemId);
      }
      
      // 최종 장바구니 상태 로드
      await loadCartItems();
      state = state.copyWith(selectedItemIds: []);
    } catch (error) {
      // 에러 시 롤백
      await loadCartItems();
      state = state.copyWith(error: error.toString());
      rethrow;
    }
  }

  // 아이템 선택/해제
  void toggleItemSelection(String itemId) {
    final selectedIds = [...state.selectedItemIds];
    
    if (selectedIds.contains(itemId)) {
      selectedIds.remove(itemId);
    } else {
      selectedIds.add(itemId);
    }
    
    state = state.copyWith(selectedItemIds: selectedIds);
  }

  // 전체 선택/해제
  void toggleSelectAll() {
    if (state.isAllSelected) {
      state = state.copyWith(selectedItemIds: []);
    } else {
      state = state.copyWith(selectedItemIds: state.items.map((item) => item.id).toList());
    }
  }

  // 특정 아이템들 선택
  void selectItems(List<String> itemIds) {
    state = state.copyWith(selectedItemIds: itemIds);
  }

  // 모든 선택 해제
  void clearSelection() {
    state = state.copyWith(selectedItemIds: []);
  }

  // 에러 클리어
  void clearError() {
    state = state.copyWith(error: null);
  }

  // 장바구니 비우기
  Future<void> clearCart() async {
    try {
      await _cartService.clearCart();
      state = const CartState();
    } catch (error) {
      state = state.copyWith(error: error.toString());
      rethrow;
    }
  }
}

// Cart Provider
final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  final cartService = ref.read(cartServiceProvider);
  return CartNotifier(cartService);
});

// 편의 Provider들
final cartItemsProvider = Provider<List<CartItem>>((ref) {
  return ref.watch(cartProvider).items;
});

final selectedCartItemsProvider = Provider<List<CartItem>>((ref) {
  return ref.watch(cartProvider).selectedItems;
});

final cartSummaryProvider = Provider<CartSummary>((ref) {
  return ref.watch(cartProvider).summary;
});

final cartTotalSummaryProvider = Provider<CartSummary>((ref) {
  return ref.watch(cartProvider).totalSummary;
});

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).items.length;
});

final cartTotalQuantityProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).totalSummary.totalQuantity;
});

final isCartLoadingProvider = Provider<bool>((ref) {
  return ref.watch(cartProvider).isLoading;
});

final cartErrorProvider = Provider<String?>((ref) {
  return ref.watch(cartProvider).error;
});