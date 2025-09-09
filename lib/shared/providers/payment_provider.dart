import 'package:flutter/material.dart';
import '../models/payment_models.dart';
import '../services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentService _paymentService;

  PaymentProvider(this._paymentService);

  // 현재 상태
  bool _isLoading = false;
  String? _error;

  // 주문 정보
  Order? _currentOrder;
  
  // 결제 관련 정보
  PaymentMethod _selectedPaymentMethod = PaymentMethod.card;
  PaymentResponse? _paymentResponse;
  PaymentResult? _paymentResult;
  
  // 추가 결제 정보
  String? _notiUrl;
  String? _hppMethod = '2'; // 기본값: 실물
  
  // 배송지 정보
  List<Map<String, dynamic>> _addresses = [];
  Map<String, dynamic>? _selectedAddress;
  
  // 쿠폰 정보
  List<Map<String, dynamic>> _availableCoupons = [];
  Map<String, dynamic>? _selectedCoupon;
  
  // 배송 메모
  String? _deliveryMemo;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  Order? get currentOrder => _currentOrder;
  PaymentMethod get selectedPaymentMethod => _selectedPaymentMethod;
  PaymentResponse? get paymentResponse => _paymentResponse;
  PaymentResult? get paymentResult => _paymentResult;
  String? get notiUrl => _notiUrl;
  String? get hppMethod => _hppMethod;
  List<Map<String, dynamic>> get addresses => _addresses;
  Map<String, dynamic>? get selectedAddress => _selectedAddress;
  List<Map<String, dynamic>> get availableCoupons => _availableCoupons;
  Map<String, dynamic>? get selectedCoupon => _selectedCoupon;
  String? get deliveryMemo => _deliveryMemo;

  // 결제 금액 계산
  Map<String, double> get paymentAmounts {
    if (_currentOrder == null) return {};

    double couponDiscount = 0;
    if (_selectedCoupon != null) {
      final discountMode = _selectedCoupon!['discount_mode'];
      final discountAmount = _selectedCoupon!['discount_amount'].toDouble();
      final discountMax = _selectedCoupon!['discount_max']?.toDouble();
      final minOrderAmount = _selectedCoupon!['min_order_amount']?.toDouble() ?? 0;

      if (_currentOrder!.totalAmount >= minOrderAmount) {
        if (discountMode == 'amount') {
          couponDiscount = discountAmount;
        } else if (discountMode == 'percent') {
          couponDiscount = _currentOrder!.totalAmount * (discountAmount / 100);
          if (discountMax != null && couponDiscount > discountMax) {
            couponDiscount = discountMax;
          }
        }
      }
    }

    return _paymentService.calculatePaymentAmounts(
      totalAmount: _currentOrder!.totalAmount,
      discountAmount: _currentOrder!.discountAmount,
      deliveryFee: _currentOrder!.deliveryFee,
      couponDiscount: couponDiscount,
    );
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // 현재 주문 설정
  void setCurrentOrder(Order order) {
    _currentOrder = order;
    notifyListeners();
  }

  // 장바구니에서 주문 생성
  Future<void> createOrderFromCart({
    required List<String> cartItemIds,
    required String addressId,
    String? deliveryMemo,
    String? couponId,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      _currentOrder = await _paymentService.createOrder(
        cartItemIds: cartItemIds,
        addressId: addressId,
        deliveryMemo: deliveryMemo,
        couponId: couponId,
      );

      _deliveryMemo = deliveryMemo;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // 바로 주문 생성
  Future<void> createDirectOrder({
    required String productId,
    String? skuId,
    required int quantity,
    required String addressId,
    String? deliveryMemo,
    String? couponId,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      _currentOrder = await _paymentService.createDirectOrder(
        productId: productId,
        skuId: skuId,
        quantity: quantity,
        addressId: addressId,
        deliveryMemo: deliveryMemo,
        couponId: couponId,
      );

      _deliveryMemo = deliveryMemo;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // 주문 정보 로드
  Future<void> loadOrder(String orderId) async {
    try {
      _setLoading(true);
      _setError(null);

      _currentOrder = await _paymentService.getOrder(orderId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // 배송지 목록 로드
  Future<void> loadAddresses(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      _addresses = await _paymentService.getUserAddresses(userId);
      
      // 기본 배송지 자동 선택
      final defaultAddress = _addresses.where((addr) => addr['isDefault'] == true).firstOrNull;
      if (defaultAddress != null) {
        _selectedAddress = defaultAddress;
      } else if (_addresses.isNotEmpty) {
        _selectedAddress = _addresses.first;
      }
      
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // 사용 가능한 쿠폰 로드
  Future<void> loadAvailableCoupons(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      _availableCoupons = await _paymentService.getAvailableCoupons(userId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // 결제 수단 선택
  void selectPaymentMethod(PaymentMethod method) {
    _selectedPaymentMethod = method;
    
    // 결제 수단별 초기 설정
    switch (method) {
      case PaymentMethod.virtualAccount:
        _notiUrl = 'https://yourdomain.com/payment/noti'; // 실제 도메인으로 변경
        break;
      case PaymentMethod.phone:
        _hppMethod = '2'; // 실물 상품
        break;
      default:
        _notiUrl = null;
        _hppMethod = null;
    }
    
    notifyListeners();
  }

  // 배송지 선택
  void selectAddress(Map<String, dynamic> address) {
    _selectedAddress = address;
    notifyListeners();
  }

  // 쿠폰 선택/해제
  void toggleCoupon(Map<String, dynamic>? coupon) {
    if (_selectedCoupon == coupon) {
      _selectedCoupon = null;
    } else {
      _selectedCoupon = coupon;
    }
    notifyListeners();
  }

  // 배송 메모 설정
  void setDeliveryMemo(String memo) {
    _deliveryMemo = memo;
    notifyListeners();
  }

  // 휴대폰 결제 상품 유형 설정
  void setHppMethod(String method) {
    _hppMethod = method;
    notifyListeners();
  }

  // 이니시스 결제 요청
  Future<bool> requestPayment(String returnUrl) async {
    if (_currentOrder == null) {
      _setError('주문 정보가 없습니다.');
      return false;
    }

    try {
      _setLoading(true);
      _setError(null);

      // 결제 수단별 검증
      final additionalData = <String, dynamic>{
        if (_notiUrl != null) 'notiUrl': _notiUrl,
        if (_hppMethod != null) 'hppMethod': _hppMethod,
      };

      if (!_paymentService.validatePaymentMethod(_selectedPaymentMethod, additionalData)) {
        _setError('선택한 결제 수단에 필요한 정보가 부족합니다.');
        return false;
      }

      _paymentResponse = await _paymentService.requestInicisPayment(
        orderId: _currentOrder!.id,
        paymentMethod: _selectedPaymentMethod,
        returnUrl: returnUrl,
        notiUrl: _notiUrl,
        hppMethod: _hppMethod,
      );

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // 결제 결과 처리
  Future<void> processPaymentResult(Map<String, String> callbackParams) async {
    try {
      _setLoading(true);
      _setError(null);

      _paymentResult = await _paymentService.processPaymentCallback(callbackParams);
      
      // 결제 성공시 주문 정보 업데이트
      if (_paymentResult?.success == true && _paymentResult?.order != null) {
        _currentOrder = _paymentResult!.order;
      }

      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // 주문 취소
  Future<bool> cancelOrder() async {
    if (_currentOrder == null) return false;

    try {
      _setLoading(true);
      _setError(null);

      await _paymentService.cancelOrder(_currentOrder!.id);
      
      // 주문 정보 다시 로드
      await loadOrder(_currentOrder!.id);
      
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // 환불 요청
  Future<bool> requestRefund(double refundAmount, String? refundReason) async {
    if (_currentOrder == null) return false;

    try {
      _setLoading(true);
      _setError(null);

      await _paymentService.requestRefund(
        orderId: _currentOrder!.id,
        refundAmount: refundAmount,
        refundReason: refundReason,
      );

      // 주문 정보 다시 로드
      await loadOrder(_currentOrder!.id);
      
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // 상태 초기화
  void reset() {
    _currentOrder = null;
    _selectedPaymentMethod = PaymentMethod.card;
    _paymentResponse = null;
    _paymentResult = null;
    _notiUrl = null;
    _hppMethod = '2';
    _selectedAddress = null;
    _selectedCoupon = null;
    _deliveryMemo = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  // 특정 단계별 상태 초기화
  void resetPaymentFlow() {
    _paymentResponse = null;
    _paymentResult = null;
    _error = null;
    notifyListeners();
  }
}