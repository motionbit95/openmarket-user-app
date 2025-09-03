import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/wishlist_model.dart';

class WishlistService {
  static const String _baseUrl = ApiConstants.baseUrl;

  Future<List<WishlistProduct>> getUserWishlist(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/user-like-products/products/$userId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => WishlistProduct.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Failed to load wishlist: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<String>> getUserWishlistIds(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/user-like-products/$userId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((id) => id.toString()).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Failed to load wishlist IDs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<bool> addToWishlist(String userId, String productId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/user-like-products'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'userId': userId,
          'productId': productId,
        }),
      );

      if (response.statusCode == 201) {
        return true;
      } else if (response.statusCode == 409) {
        throw Exception('이미 관심상품에 등록되어 있습니다.');
      } else {
        throw Exception('Failed to add to wishlist: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<bool> removeFromWishlist(String userId, String productId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/user-like-products'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'userId': userId,
          'productId': productId,
        }),
      );

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 404) {
        throw Exception('관심상품에서 찾을 수 없습니다.');
      } else {
        throw Exception('Failed to remove from wishlist: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<bool> removeAllFromWishlist(String userId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/user-like-products/all/$userId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 404) {
        throw Exception('사용자를 찾을 수 없습니다.');
      } else {
        throw Exception('Failed to remove all from wishlist: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<bool> isProductInWishlist(String userId, String productId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/user-like-products/$userId/$productId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return jsonData['isLiked'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }
}