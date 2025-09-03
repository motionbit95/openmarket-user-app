import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/order_model.dart';

class OrderService {
  static const String _baseUrl = ApiConstants.baseUrl;

  Future<List<Order>> getUserOrders(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/orders/user/$userId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Order.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Failed to load orders: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Order> getOrderById(String orderId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/orders/$orderId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Order.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        throw Exception('Order not found');
      } else {
        throw Exception('Failed to load order: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<bool> cancelOrder(String orderId, String? reason) async {
    try {
      final response = await http.patch(
        Uri.parse('$_baseUrl/orders/$orderId/cancel'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'reason': reason ?? '사용자 요청',
        }),
      );

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 400) {
        throw Exception('취소할 수 없는 주문입니다.');
      } else if (response.statusCode == 404) {
        throw Exception('주문을 찾을 수 없습니다.');
      } else {
        throw Exception('Failed to cancel order: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Order> createOrderFromCart({
    required String userId,
    required String addressId,
    required String paymentMethod,
    String? deliveryMemo,
    String? usedCouponId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/orders/create-from-cart'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'userId': userId,
          'addressId': addressId,
          'paymentMethod': paymentMethod,
          if (deliveryMemo != null) 'deliveryMemo': deliveryMemo,
          if (usedCouponId != null) 'usedCouponId': usedCouponId,
        }),
      );

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        return Order.fromJson(jsonData);
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? '잘못된 요청입니다.');
      } else {
        throw Exception('Failed to create order: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}