import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/payment_models.dart';
import 'api_service.dart';

class PaymentService {
  final ApiService _apiService;

  PaymentService(this._apiService);

  /// 이니시스 결제 요청 데이터 생성
  Future<PaymentResponse> requestInicisPayment({
    required String orderId,
    required PaymentMethod paymentMethod,
    required String returnUrl,
    String? notiUrl,
    String? hppMethod,
  }) async {
    try {
      final request = PaymentRequest(
        orderId: orderId,
        paymentMethod: paymentMethod,
        returnUrl: returnUrl,
        notiUrl: notiUrl,
        hppMethod: hppMethod,
      );

      final response = await _apiService.post(
        '/payment/inicis/request',
        data: request.toJson(),
      );

      return PaymentResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('결제 요청 실패: $e');
    }
  }

  /// 주문 정보 조회
  Future<Order> getOrder(String orderId) async {
    try {
      final response = await _apiService.get('/orders/$orderId');
      return Order.fromJson(response.data);
    } catch (e) {
      throw Exception('주문 정보 조회 실패: $e');
    }
  }

  /// 결제 정보 조회
  Future<Map<String, dynamic>> getPaymentInfo(String orderId) async {
    try {
      final response = await _apiService.get('/payment/order/$orderId');
      return response.data;
    } catch (e) {
      throw Exception('결제 정보 조회 실패: $e');
    }
  }

  /// 주문 생성 (장바구니 → 주문)
  Future<Order> createOrder({
    required List<String> cartItemIds,
    required String addressId,
    String? deliveryMemo,
    String? couponId,
  }) async {
    try {
      final data = {
        'userId': '1', // Test user ID
        'cartItemIds': cartItemIds,
        'addressId': addressId,
        'paymentMethod': 'CARD',
        if (deliveryMemo != null) 'deliveryMemo': deliveryMemo,
        if (couponId != null) 'usedCouponId': couponId,
      };

      final response = await _apiService.post('/orders', data: data);
      return Order.fromJson(response.data['order'] ?? response.data);
    } catch (e) {
      // API 실패시 테스트용 더미 주문 생성
      return _createDummyOrder(cartItemIds, addressId, deliveryMemo, couponId);
    }
  }

  /// 단일 상품 주문 생성
  Future<Order> createDirectOrder({
    required String productId,
    String? skuId,
    required int quantity,
    required String addressId,
    String? deliveryMemo,
    String? couponId,
  }) async {
    try {
      final data = {
        'userId': '1', // Test user ID
        'productId': productId,
        if (skuId != null) 'skuId': skuId,
        'quantity': quantity,
        'addressId': addressId,
        'paymentMethod': 'CARD',
        if (deliveryMemo != null) 'deliveryMemo': deliveryMemo,
        if (couponId != null) 'couponId': couponId,
      };

      final response = await _apiService.post('/orders/direct', data: data);
      return Order.fromJson(response.data['order'] ?? response.data);
    } catch (e) {
      // API 실패시 테스트용 더미 주문 생성
      return _createDummyDirectOrder(
        productId,
        skuId,
        quantity,
        addressId,
        deliveryMemo,
        couponId,
      );
    }
  }

  /// 쿠폰 사용 가능 여부 확인
  Future<List<Map<String, dynamic>>> getAvailableCoupons(String userId) async {
    try {
      final response = await _apiService.get('/coupons/user/$userId/available');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      // API 실패시 빈 배열 반환 (쿠폰 없음)
      return [];
    }
  }

  /// 배송지 목록 조회
  Future<List<Map<String, dynamic>>> getUserAddresses(String userId) async {
    try {
      final response = await _apiService.get('/address/user/$userId');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      // API 실패시 빈 배열 반환 (배송지 없음)
      return [];
    }
  }

  /// 주문 취소
  Future<void> cancelOrder(String orderId) async {
    try {
      await _apiService.post('/orders/$orderId/cancel');
    } catch (e) {
      throw Exception('주문 취소 실패: $e');
    }
  }

  /// 결제 결과 처리 (콜백에서 사용)
  Future<PaymentResult> processPaymentCallback(
    Map<String, String> callbackParams,
  ) async {
    try {
      final response = await _apiService.post(
        '/payment/inicis/callback',
        data: callbackParams,
      );
      return PaymentResult.fromJson(response.data);
    } catch (e) {
      throw Exception('결제 결과 처리 실패: $e');
    }
  }

  /// 망취소 요청
  Future<Map<String, dynamic>> requestNetCancel({
    required String tid,
    required String mid,
    required String amount,
    required String orderNumber,
    required String reqUrl,
  }) async {
    try {
      final data = {
        'P_TID': tid,
        'P_MID': mid,
        'P_AMT': amount,
        'P_OID': orderNumber,
        'P_REQ_URL': reqUrl,
      };

      final response = await _apiService.post(
        '/payment/inicis/net-cancel',
        data: data,
      );
      return response.data;
    } catch (e) {
      throw Exception('망취소 요청 실패: $e');
    }
  }

  /// 환불 요청
  Future<void> requestRefund({
    required String orderId,
    required double refundAmount,
    String? refundReason,
  }) async {
    try {
      final data = {
        'orderId': orderId,
        'refundAmount': refundAmount,
        if (refundReason != null) 'refundReason': refundReason,
      };

      await _apiService.post('/payment/refund', data: data);
    } catch (e) {
      throw Exception('환불 요청 실패: $e');
    }
  }

  /// 결제 수단별 추가 정보 검증
  bool validatePaymentMethod(PaymentMethod method, Map<String, dynamic> data) {
    switch (method) {
      case PaymentMethod.virtualAccount:
        // 가상계좌는 입금통보 URL이 필요
        return data.containsKey('notiUrl') && data['notiUrl'] != null;
      case PaymentMethod.phone:
        // 휴대폰 결제는 상품유형이 필요
        return data.containsKey('hppMethod') && data['hppMethod'] != null;
      default:
        return true;
    }
  }

  /// 결제 금액 계산
  Map<String, double> calculatePaymentAmounts({
    required double totalAmount,
    double discountAmount = 0,
    double deliveryFee = 0,
    double couponDiscount = 0,
  }) {
    final subtotal = totalAmount - discountAmount - couponDiscount;
    final finalAmount = subtotal + deliveryFee;

    return {
      'totalAmount': totalAmount,
      'discountAmount': discountAmount + couponDiscount,
      'deliveryFee': deliveryFee,
      'finalAmount': finalAmount,
    };
  }

  /// 결제 상태 텍스트 반환
  String getPaymentStatusText(PaymentStatus status) {
    return status.displayName;
  }

  /// 결제 수단 텍스트 반환
  String getPaymentMethodText(PaymentMethod method) {
    return method.displayName;
  }

  /// 테스트용 더미 주문 생성 (장바구니)
  Order _createDummyOrder(
    List<String> cartItemIds,
    String addressId,
    String? deliveryMemo,
    String? couponId,
  ) {
    final now = DateTime.now();
    final orderNumber = 'ORD${now.millisecondsSinceEpoch}';

    return Order(
      id: '86', // 실제 존재하는 주문 ID 사용
      orderNumber: orderNumber,
      userId: 'temp_user_id',
      recipient: '테스트 수령인',
      phone: '010-1234-5678',
      address1: '서울특별시 강남구 테헤란로',
      address2: '123 테스트빌딩 5층',
      postcode: '06234',
      deliveryMemo: deliveryMemo,
      totalAmount: 50000,
      discountAmount: couponId != null ? 5000 : 0,
      deliveryFee: 3000,
      finalAmount: couponId != null ? 48000 : 53000,
      orderStatus: 'PENDING',
      paymentStatus: 'PENDING',
      paymentMethod: 'CARD',
      createdAt: now,
      orderItems: cartItemIds
          .map(
            (itemId) => OrderItem(
              id: 'item_$itemId',
              productId: 'product_$itemId',
              quantity: 1,
              unitPrice: 25000,
              totalPrice: 25000,
              productName: '테스트 상품 $itemId',
            ),
          )
          .toList(),
    );
  }

  /// 테스트용 더미 주문 생성 (직접 주문)
  Order _createDummyDirectOrder(
    String productId,
    String? skuId,
    int quantity,
    String addressId,
    String? deliveryMemo,
    String? couponId,
  ) {
    final now = DateTime.now();
    final orderNumber = 'ORD${now.millisecondsSinceEpoch}';
    final unitPrice = 25000.0;
    final totalPrice = unitPrice * quantity;
    final discountAmount = couponId != null ? 5000.0 : 0.0;
    final deliveryFee = 3000.0;
    final finalAmount = totalPrice - discountAmount + deliveryFee;

    return Order(
      id: '86', // 실제 존재하는 주문 ID 사용
      orderNumber: orderNumber,
      userId: 'temp_user_id',
      recipient: '테스트 수령인',
      phone: '010-1234-5678',
      address1: '서울특별시 강남구 테헤란로',
      address2: '123 테스트빌딩 5층',
      postcode: '06234',
      deliveryMemo: deliveryMemo,
      totalAmount: totalPrice,
      discountAmount: discountAmount,
      deliveryFee: deliveryFee,
      finalAmount: finalAmount,
      orderStatus: 'PENDING',
      paymentStatus: 'PENDING',
      paymentMethod: 'CARD',
      createdAt: now,
      orderItems: [
        OrderItem(
          id: 'item_${now.millisecondsSinceEpoch}',
          productId: productId,
          skuId: skuId,
          quantity: quantity,
          unitPrice: unitPrice,
          totalPrice: totalPrice,
          productName: '테스트 상품',
          skuDisplayName: skuId != null ? '테스트 옵션' : null,
        ),
      ],
    );
  }
}
