import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/wishlist_model.dart';

class WishlistService {
  static const String baseUrl = ApiConstants.baseUrl;

  Future<List<WishlistProduct>> getUserWishlist(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user-like-products/products/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => WishlistProduct.fromJson(json)).toList();
      } else {
        throw Exception('찜한 상품을 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<bool> addToWishlist(String userId, String productId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user-like-products'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'productId': productId,
        }),
      );

      return response.statusCode == 201;
    } catch (e) {
      throw Exception('찜하기 추가 실패: $e');
    }
  }

  Future<bool> removeFromWishlist(String userId, String productId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/user-like-products'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'productId': productId,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('찜하기 삭제 실패: $e');
    }
  }

  Future<bool> removeAllFromWishlist(String userId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/user-like-products/all/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('모든 찜하기 삭제 실패: $e');
    }
  }

  Future<bool> isLiked(String userId, String productId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user-like-products/$userId/$productId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['isLiked'] ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<List<String>> getUserWishlistIds(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user-like-products/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((id) => id.toString()).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<int> getProductLikeCount(String productId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user-like-products/count/$productId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['count'] ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }
}