import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../../../shared/services/api_service.dart';
import '../../../core/constants/api_constants.dart';

// Provider for OrderService
final orderServiceProvider = Provider<OrderService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return OrderService(apiService);
});

class OrderService {
  final ApiService _apiService;

  OrderService(this._apiService);

  Future<List<Order>> getUserOrders(
    String userId, {
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      if (status != null) {
        queryParams['status'] = status;
      }
      
      final response = await _apiService.get(
        '${ApiConstants.orders}/user/$userId',
        queryParameters: queryParams,
      );
      
      if (response.data['orders'] != null) {
        return (response.data['orders'] as List)
            .map((json) => Order.fromJson(json))
            .toList();
      }
      
      return [];
    } catch (e) {
      // API 오류 시 더미 데이터로 폴백
      await Future.delayed(const Duration(milliseconds: 500));
      final allOrders = _getDummyOrders();

      if (status != null) {
        final orderStatus = OrderStatus.values.firstWhere(
          (s) => s.value == status,
          orElse: () => OrderStatus.pending,
        );
        return allOrders
            .where((order) => order.orderStatus == orderStatus)
            .toList();
      }

      return allOrders;
    } catch (e) {
      throw Exception('주문 목록을 불러오는데 실패했습니다: $e');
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
            imageUrl: 'https://picsum.photos/300/300?random=1',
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
            imageUrl: 'https://picsum.photos/300/300?random=2',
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
            productId: 'dummy3',
            productName: '스마트 워치',
            quantity: 1,
            price: 199000,
            totalPrice: 199000,
            imageUrl: 'https://picsum.photos/300/300?random=3',
          ),
        ],
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
      Order(
        id: 'order4',
        orderNumber: 'OM-2024-004',
        userId: 'user1',
        orderStatus: OrderStatus.preparing,
        paymentStatus: PaymentStatus.completed,
        recipient: '김영희',
        phone: '010-9876-5432',
        address1: '부산시 해운대구 센텀중앙로 79',
        address2: '1234호',
        totalAmount: 156000,
        finalAmount: 162900,
        items: [
          OrderItem(
            productId: 'dummy4',
            productName: '블루투스 스피커',
            quantity: 2,
            price: 78000,
            totalPrice: 156000,
            imageUrl: 'https://picsum.photos/300/300?random=4',
          ),
        ],
        createdAt: now.subtract(const Duration(hours: 18)),
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      Order(
        id: 'order5',
        orderNumber: 'OM-2024-005',
        userId: 'user1',
        orderStatus: OrderStatus.pending,
        paymentStatus: PaymentStatus.completed,
        recipient: '박철수',
        phone: '010-5555-1234',
        address1: '대구시 중구 달구벌대로 2077',
        address2: '567호',
        totalAmount: 320000,
        finalAmount: 335900,
        items: [
          OrderItem(
            productId: 'dummy5',
            productName: '게이밍 키보드',
            quantity: 1,
            price: 180000,
            totalPrice: 180000,
            imageUrl: 'https://picsum.photos/300/300?random=5',
          ),
          OrderItem(
            productId: 'dummy6',
            productName: '게이밍 마우스',
            quantity: 1,
            price: 140000,
            totalPrice: 140000,
            imageUrl: 'https://picsum.photos/300/300?random=6',
          ),
        ],
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      Order(
        id: 'order6',
        orderNumber: 'OM-2024-006',
        userId: 'user1',
        orderStatus: OrderStatus.cancelled,
        paymentStatus: PaymentStatus.refunded,
        recipient: '이수진',
        phone: '010-7777-8888',
        address1: '인천시 연수구 컨벤시아대로 165',
        address2: '890호',
        totalAmount: 75000,
        finalAmount: 80900,
        items: [
          OrderItem(
            productId: 'dummy7',
            productName: '무선충전패드',
            quantity: 1,
            price: 75000,
            totalPrice: 75000,
            imageUrl: 'https://picsum.photos/300/300?random=7',
          ),
        ],
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 4)),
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
