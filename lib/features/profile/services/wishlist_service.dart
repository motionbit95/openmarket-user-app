import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../shared/models/product_model.dart';
import '../models/wishlist_model.dart';

class WishlistService {
  static const String _wishlistKey = 'local_wishlist';

  Future<List<WishlistProduct>> getUserWishlist(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final wishlistJson = prefs.getString('${_wishlistKey}_$userId');

      if (wishlistJson == null) {
        return [];
      }

      final List<dynamic> data = jsonDecode(wishlistJson);
      return data.map((json) => WishlistProduct.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  List<WishlistProduct> _getDummyWishlist() {
    return [
      WishlistProduct(
        productId: 'dummy2',
        productName: '무선 이어폰',
        price: 89000,
        imageUrl:
            'https://via.placeholder.com/300x300/4ECDC4/FFFFFF?text=Product2',
        categoryName: '전자제품',
        isAvailable: true,
      ),
      WishlistProduct(
        productId: 'dummy5',
        productName: '스마트 워치',
        price: 199000,
        imageUrl:
            'https://via.placeholder.com/300x300/FECA57/FFFFFF?text=Product5',
        categoryName: '전자제품',
        isAvailable: true,
      ),
      WishlistProduct(
        productId: 'dummy6',
        productName: '블루투스 스피커',
        price: 79000,
        imageUrl:
            'https://via.placeholder.com/300x300/FF9FF3/FFFFFF?text=Product6',
        categoryName: '전자제품',
        isAvailable: true,
      ),
    ];
  }

  Future<bool> addToWishlist(String userId, String productId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentWishlist = await getUserWishlist(userId);

      // 이미 존재하는지 확인
      final exists = currentWishlist.any((item) => item.productId == productId);
      if (exists) return false;

      // 새 아이템 추가 (실제 앱에서는 Product 정보가 필요)
      final newItem = WishlistProduct(
        productId: productId,
        productName: '상품 $productId',
        price: 50000,
        imageUrl:
            'https://via.placeholder.com/300x300/E0E0E0/FFFFFF?text=Product',
        categoryName: '기타',
        isAvailable: true,
      );

      final updatedWishlist = [newItem, ...currentWishlist];
      final wishlistJson = jsonEncode(
        updatedWishlist.map((item) => item.toJson()).toList(),
      );
      await prefs.setString('${_wishlistKey}_$userId', wishlistJson);

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeFromWishlist(String userId, String productId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentWishlist = await getUserWishlist(userId);

      final updatedWishlist = currentWishlist
          .where((item) => item.productId != productId)
          .toList();
      final wishlistJson = jsonEncode(
        updatedWishlist.map((item) => item.toJson()).toList(),
      );
      await prefs.setString('${_wishlistKey}_$userId', wishlistJson);

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeAllFromWishlist(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('${_wishlistKey}_$userId');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isLiked(String userId, String productId) async {
    try {
      final wishlist = await getUserWishlist(userId);
      return wishlist.any((item) => item.productId == productId);
    } catch (e) {
      return false;
    }
  }

  Future<List<String>> getUserWishlistIds(String userId) async {
    try {
      final wishlist = await getUserWishlist(userId);
      return wishlist.map((item) => item.productId).toList();
    } catch (e) {
      return [];
    }
  }

  Future<int> getProductLikeCount(String productId) async {
    // 로컬 구현에서는 임시로 랜덤 값 반환
    return DateTime.now().millisecondsSinceEpoch % 100;
  }
}
