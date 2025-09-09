import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/api_client.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';

class CartService {
  final ApiClient _apiClient;
  static const String _cartKey = 'local_cart';

  CartService(this._apiClient);

  // 로컬 장바구니 로드
  Future<Cart> getLocalCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString(_cartKey);
      
      if (cartJson == null) return const Cart();
      
      final cartData = jsonDecode(cartJson) as Map<String, dynamic>;
      final items = (cartData['items'] as List<dynamic>)
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList();
          
      return Cart.fromItems(items);
    } catch (e) {
      return const Cart();
    }
  }

  // 로컬 장바구니 저장
  Future<void> _saveLocalCart(Cart cart) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartData = {
        'items': cart.items.map((item) => item.toJson()).toList(),
        'updatedAt': DateTime.now().toIso8601String(),
      };
      await prefs.setString(_cartKey, jsonEncode(cartData));
    } catch (e) {
      // 저장 실패는 조용히 처리
    }
  }

  // 서버 장바구니 조회 (로그인 시)
  Future<Cart> getServerCart() async {
    try {
      // 임시 사용자 ID (실제로는 인증 토큰에서 가져와야 함)
      const userId = '1';
      final response = await _apiClient.dio.get('/cart/$userId');
      
      if (response.data != null) {
        final items = response.data['items'] != null 
            ? (response.data['items'] as List<dynamic>)
                .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
                .toList()
            : <CartItem>[];
        return Cart.fromItems(items);
      }
      
      return const Cart();
    } catch (e) {
      // 서버 오류시 로컬 장바구니 반환
      return getLocalCart();
    }
  }

  // 장바구니에 상품 추가
  Future<Cart> addToCart({
    required Product product,
    int quantity = 1,
    String? skuId,
    Map<String, dynamic>? options,
  }) async {
    try {
      // 서버에 추가 시도 (로그인된 경우)
      await _tryAddToServer(
        productId: product.id,
        quantity: quantity,
        skuId: skuId,
        options: options,
      );
    } catch (e) {
      // 서버 오류는 무시하고 로컬에만 추가
    }

    // 로컬 장바구니에 추가
    final currentCart = await getLocalCart();
    final newItem = CartItem.local(
      productId: product.id,
      skuId: skuId,
      quantity: quantity,
      unitPrice: product.finalPrice,
      productName: product.productName,
      skuCode: skuId,
      optionSnapshot: options,
      product: product,
    );

    // 같은 상품이 이미 있는지 확인
    final existingIndex = currentCart.items.indexWhere(
      (item) => item.productId == product.id && item.skuId == skuId,
    );

    List<CartItem> updatedItems;
    if (existingIndex >= 0) {
      // 기존 상품의 수량 증가
      final existingItem = currentCart.items[existingIndex];
      final updatedItem = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );
      updatedItems = List.from(currentCart.items);
      updatedItems[existingIndex] = updatedItem;
    } else {
      // 새 상품 추가
      updatedItems = [...currentCart.items, newItem];
    }

    final updatedCart = Cart.fromItems(updatedItems);
    await _saveLocalCart(updatedCart);
    return updatedCart;
  }

  // 장바구니 상품 수량 업데이트
  Future<Cart> updateQuantity({
    required String itemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      return removeFromCart(itemId: itemId);
    }

    try {
      // 서버 업데이트 시도
      await _tryUpdateServerQuantity(itemId, quantity);
    } catch (e) {
      // 서버 오류는 무시
    }

    // 로컬 장바구니 업데이트
    final currentCart = await getLocalCart();
    final updatedItems = currentCart.items.map((item) {
      if (item.id == itemId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();

    final updatedCart = Cart.fromItems(updatedItems);
    await _saveLocalCart(updatedCart);
    return updatedCart;
  }

  // 장바구니에서 상품 삭제
  Future<Cart> removeFromCart({required String itemId}) async {
    try {
      // 서버에서 삭제 시도
      await _tryRemoveFromServer(itemId);
    } catch (e) {
      // 서버 오류는 무시
    }

    // 로컬 장바구니에서 삭제
    final currentCart = await getLocalCart();
    final updatedItems = currentCart.items
        .where((item) => item.id != itemId)
        .toList();

    final updatedCart = Cart.fromItems(updatedItems);
    await _saveLocalCart(updatedCart);
    return updatedCart;
  }

  // 장바구니 비우기
  Future<Cart> clearCart() async {
    try {
      // 서버 장바구니 비우기 시도
      const userId = '1';
      await _apiClient.dio.delete('/cart/all/$userId');
    } catch (e) {
      // 서버 오류는 무시
    }

    // 로컬 장바구니 비우기
    const emptyCart = Cart();
    await _saveLocalCart(emptyCart);
    return emptyCart;
  }

  // 서버에 상품 추가 시도
  Future<void> _tryAddToServer({
    required String productId,
    required int quantity,
    String? skuId,
    Map<String, dynamic>? options,
  }) async {
    // 임시 사용자 ID
    const userId = '1';
    
    await _apiClient.dio.post('/cart/add', data: {
      'userId': userId,
      'productId': productId,
      'quantity': quantity,
      'price': 25000, // 임시 가격 (실제로는 상품 정보에서 가져와야 함)
      if (skuId != null) 'skuId': skuId,
      if (options != null) 'options': options,
    });
  }

  // 서버에서 수량 업데이트 시도
  Future<void> _tryUpdateServerQuantity(String itemId, int quantity) async {
    await _apiClient.dio.patch('/cart/item/$itemId', data: {
      'quantity': quantity,
    });
  }

  // 서버에서 삭제 시도
  Future<void> _tryRemoveFromServer(String itemId) async {
    await _apiClient.dio.delete('/cart/item/$itemId');
  }

  // 로컬과 서버 장바구니 동기화 (로그인 시 호출)
  Future<Cart> syncCart() async {
    try {
      final localCart = await getLocalCart();
      if (localCart.isEmpty) {
        return getServerCart();
      }

      // 로컬 장바구니를 서버에 업로드
      for (final item in localCart.items) {
        await _tryAddToServer(
          productId: item.productId,
          quantity: item.quantity,
          skuId: item.skuId,
          options: item.optionSnapshot,
        );
      }

      // 서버 장바구니를 가져와서 반환
      final serverCart = await getServerCart();
      await _saveLocalCart(serverCart);
      return serverCart;
    } catch (e) {
      // 동기화 실패시 로컬 장바구니 반환
      return getLocalCart();
    }
  }
}