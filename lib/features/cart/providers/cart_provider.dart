import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/cart_item_model.dart';
import '../../../shared/services/api_service.dart';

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

// 장바구니 Notifier
class CartNotifier extends StateNotifier<CartState> {
  final ApiService _apiService;

  CartNotifier(this._apiService) : super(const CartState());

  // 장바구니 아이템 로드
  Future<void> loadCartItems() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final response = await _apiService.get('/api/cart');
      
      if (response.data['success'] == true) {
        final itemsData = response.data['data'] as List;
        final items = itemsData.map((json) => CartItem.fromJson(json)).toList();
        
        state = state.copyWith(
          items: items,
          isLoading: false,
        );
      } else {
        throw Exception(response.data['message'] ?? '장바구니를 불러올 수 없습니다');
      }
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: error.toString(),
      );
    }
  }

  // 장바구니에 상품 추가
  Future<void> addToCart({
    required String productId,
    required int quantity,
  }) async {
    try {
      final response = await _apiService.post('/api/cart', data: {
        'product_id': productId,
        'quantity': quantity,
      });

      if (response.data['success'] == true) {
        // 장바구니 새로고침
        await loadCartItems();
      } else {
        throw Exception(response.data['message'] ?? '장바구니 추가에 실패했습니다');
      }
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

      final response = await _apiService.put('/api/cart/$itemId', data: {
        'quantity': quantity,
      });

      if (response.data['success'] != true) {
        // 실패 시 롤백
        await loadCartItems();
        throw Exception(response.data['message'] ?? '수량 변경에 실패했습니다');
      }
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

      final response = await _apiService.delete('/api/cart/$itemId');

      if (response.data['success'] != true) {
        // 실패 시 롤백
        await loadCartItems();
        throw Exception(response.data['message'] ?? '상품 삭제에 실패했습니다');
      }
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

      final response = await _apiService.delete('/api/cart/bulk', data: {
        'item_ids': selectedIds,
      });

      if (response.data['success'] != true) {
        // 실패 시 롤백
        await loadCartItems();
        throw Exception(response.data['message'] ?? '선택한 상품 삭제에 실패했습니다');
      }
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
      final response = await _apiService.delete('/api/cart/all');

      if (response.data['success'] == true) {
        state = const CartState();
      } else {
        throw Exception(response.data['message'] ?? '장바구니 비우기에 실패했습니다');
      }
    } catch (error) {
      state = state.copyWith(error: error.toString());
      rethrow;
    }
  }
}

// Cart Provider
final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  final apiService = ref.read(apiServiceProvider);
  return CartNotifier(apiService);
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