import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order_model.dart';

class OrderService {
  static const String _ordersKey = 'local_orders';

  Future<List<Order>> getUserOrders(String userId, {
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      // TODO: Replace with actual API call to get user orders
      // final response = await _apiClient.get('/orders', params: {'userId': userId, 'page': page, 'limit': limit, 'status': status});
      // return response.data.map((json) => Order.fromJson(json)).toList();
      
      // For now, return empty list until API is integrated
      return [];
    } catch (e) {
      return [];
    }
  }

  List<Order> _getDummyOrders() {
    final now = DateTime.now();
    
    return [
      Order(
        id: 'order1',
        orderNumber: 'OM-2024-001',
        userId: 'user1',
        orderStatus: OrderStatus.delivered,
        paymentStatus: PaymentStatus.completed,
        recipient: '홍길동',
        phone: '010-1234-5678',
        address1: '서울시 강남구 테헤란로 123',
        address2: '456호',
        totalAmount: 29000,
        finalAmount: 31900,
        items: [
          OrderItem(
            productId: 'dummy1',
            productName: '스마트폰 케이스',
            quantity: 1,
            price: 29000,
            totalPrice: 29000,
            imageUrl: 'https://via.placeholder.com/300x300/FF6B6B/FFFFFF?text=Product1',
          ),
        ],
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Order(
        id: 'order2',
        orderNumber: 'OM-2024-002',
        userId: 'user1',
        orderStatus: OrderStatus.shipped,
        paymentStatus: PaymentStatus.completed,
        recipient: '홍길동',
        phone: '010-1234-5678',
        address1: '서울시 강남구 테헤란로 123',
        address2: '456호',
        totalAmount: 89000,
        finalAmount: 95900,
        items: [
          OrderItem(
            productId: 'dummy2',
            productName: '무선 이어폰',
            quantity: 1,
            price: 89000,
            totalPrice: 89000,
            imageUrl: 'https://via.placeholder.com/300x300/4ECDC4/FFFFFF?text=Product2',
          ),
        ],
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      Order(
        id: 'order3',
        orderNumber: 'OM-2024-003',
        userId: 'user1',
        orderStatus: OrderStatus.confirmed,
        paymentStatus: PaymentStatus.completed,
        recipient: '홍길동',
        phone: '010-1234-5678',
        address1: '서울시 강남구 테헤란로 123',
        address2: '456호',
        totalAmount: 199000,
        finalAmount: 208900,
        items: [
          OrderItem(
            productId: 'dummy5',
            productName: '스마트 워치',
            quantity: 1,
            price: 199000,
            totalPrice: 199000,
            imageUrl: 'https://via.placeholder.com/300x300/FECA57/FFFFFF?text=Product5',
          ),
        ],
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
    ];
  }

  Future<Order?> getOrderById(String orderId) async {
    try {
      final orders = _getDummyOrders();
      return orders.firstWhere(
        (order) => order.id == orderId,
        orElse: () => throw Exception('Order not found'),
      );
    } catch (e) {
      return null;
    }
  }

  Future<bool> cancelOrder(String orderId, String reason) async {
    try {
      // 로컬 구현에서는 항상 성공으로 처리
      await Future.delayed(const Duration(milliseconds: 500));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, int>> getOrderStatusCounts(String userId) async {
    try {
      final orders = _getDummyOrders();
      final counts = <String, int>{};
      
      for (final order in orders) {
        final status = order.orderStatus.toString();
        counts[status] = (counts[status] ?? 0) + 1;
      }
      
      return counts;
    } catch (e) {
      return {};
    }
  }

  String formatOrderDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  String formatOrderDateTime(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}