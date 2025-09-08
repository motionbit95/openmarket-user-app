import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/coupon_model.dart';

class CouponService {
  static const String _couponsKey = 'user_coupons';

  Future<List<Coupon>> getUserCoupons(String userId, {CouponStatus? status}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final couponsJson = prefs.getString('${_couponsKey}_$userId');
      
      List<Coupon> coupons;
      if (couponsJson == null) {
        coupons = [];
      } else {
        final List<dynamic> data = jsonDecode(couponsJson);
        coupons = data.map((json) => Coupon.fromJson(json)).toList();
      }
      
      if (status != null) {
        coupons = coupons.where((coupon) => coupon.status == status).toList();
      }
      
      coupons.sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
      return coupons;
    } catch (e) {
      return [];
    }
  }

  List<Coupon> _getDummyCoupons() {
    final now = DateTime.now();
    
    return [
      Coupon(
        id: 'coupon1',
        name: '신규가입 축하쿠폰',
        description: '첫 구매시 사용 가능한 할인 쿠폰입니다.',
        type: CouponType.discount,
        status: CouponStatus.available,
        discountAmount: 10000,
        minOrderAmount: 50000,
        issuedAt: now.subtract(const Duration(days: 1)),
        expiresAt: now.add(const Duration(days: 29)),
      ),
      Coupon(
        id: 'coupon2',
        name: '무료배송 쿠폰',
        description: '배송비 무료 쿠폰입니다.',
        type: CouponType.freeShipping,
        status: CouponStatus.available,
        minOrderAmount: 30000,
        issuedAt: now.subtract(const Duration(days: 3)),
        expiresAt: now.add(const Duration(days: 14)),
      ),
      Coupon(
        id: 'coupon3',
        name: '20% 할인쿠폰',
        description: '전상품 20% 할인 쿠폰입니다.',
        type: CouponType.discount,
        status: CouponStatus.available,
        discountPercent: 20,
        minOrderAmount: 100000,
        maxDiscountAmount: 30000,
        issuedAt: now.subtract(const Duration(days: 5)),
        expiresAt: now.add(const Duration(days: 7)),
      ),
      Coupon(
        id: 'coupon4',
        name: '5000원 할인쿠폰',
        description: '즉시 할인 쿠폰입니다.',
        type: CouponType.discount,
        status: CouponStatus.used,
        discountAmount: 5000,
        minOrderAmount: 20000,
        issuedAt: now.subtract(const Duration(days: 10)),
        expiresAt: now.add(const Duration(days: 20)),
        usedAt: now.subtract(const Duration(days: 2)),
        usedOrderId: 'order1',
      ),
      Coupon(
        id: 'coupon5',
        name: '생일축하 쿠폰',
        description: '생일 축하 특별 할인 쿠폰입니다.',
        type: CouponType.discount,
        status: CouponStatus.expired,
        discountAmount: 15000,
        minOrderAmount: 50000,
        issuedAt: now.subtract(const Duration(days: 35)),
        expiresAt: now.subtract(const Duration(days: 5)),
      ),
      Coupon(
        id: 'coupon6',
        name: '적립 쿠폰',
        description: '구매금액의 5% 적립 쿠폰입니다.',
        type: CouponType.cashback,
        status: CouponStatus.available,
        discountPercent: 5,
        maxDiscountAmount: 10000,
        issuedAt: now.subtract(const Duration(days: 2)),
        expiresAt: now.add(const Duration(days: 30)),
      ),
    ];
  }

  Future<Coupon?> getCouponById(String userId, String couponId) async {
    try {
      final coupons = await getUserCoupons(userId);
      return coupons.firstWhere(
        (coupon) => coupon.id == couponId,
        orElse: () => throw Exception('Coupon not found'),
      );
    } catch (e) {
      return null;
    }
  }

  Future<bool> useCoupon(String userId, String couponId, String orderId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final coupons = await getUserCoupons(userId);
      
      final couponIndex = coupons.indexWhere((coupon) => coupon.id == couponId);
      if (couponIndex == -1) return false;
      
      final coupon = coupons[couponIndex];
      if (!coupon.isAvailable) return false;
      
      final updatedCoupon = Coupon(
        id: coupon.id,
        name: coupon.name,
        description: coupon.description,
        type: coupon.type,
        status: CouponStatus.used,
        discountAmount: coupon.discountAmount,
        discountPercent: coupon.discountPercent,
        minOrderAmount: coupon.minOrderAmount,
        maxDiscountAmount: coupon.maxDiscountAmount,
        issuedAt: coupon.issuedAt,
        expiresAt: coupon.expiresAt,
        usedAt: DateTime.now(),
        usedOrderId: orderId,
      );
      
      coupons[couponIndex] = updatedCoupon;
      
      final couponsJson = jsonEncode(coupons.map((c) => c.toJson()).toList());
      await prefs.setString('${_couponsKey}_$userId', couponsJson);
      
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<Coupon>> getAvailableCoupons(String userId, double orderAmount) async {
    try {
      final coupons = await getUserCoupons(userId, status: CouponStatus.available);
      return coupons.where((coupon) {
        if (coupon.minOrderAmount != null) {
          return orderAmount >= coupon.minOrderAmount!;
        }
        return true;
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, int>> getCouponStatusCounts(String userId) async {
    try {
      final coupons = await getUserCoupons(userId);
      final counts = <String, int>{};
      
      for (final coupon in coupons) {
        if (coupon.isExpired && coupon.status != CouponStatus.expired) {
          counts['expired'] = (counts['expired'] ?? 0) + 1;
        } else {
          final status = coupon.status.value.toLowerCase();
          counts[status] = (counts[status] ?? 0) + 1;
        }
      }
      
      return counts;
    } catch (e) {
      return {};
    }
  }

  double calculateDiscount(Coupon coupon, double orderAmount) {
    if (!coupon.isAvailable) return 0;
    
    if (coupon.minOrderAmount != null && orderAmount < coupon.minOrderAmount!) {
      return 0;
    }
    
    if (coupon.type == CouponType.freeShipping) {
      return 0;
    }
    
    double discount = 0;
    
    if (coupon.discountAmount != null) {
      discount = coupon.discountAmount!;
    } else if (coupon.discountPercent != null) {
      discount = orderAmount * (coupon.discountPercent! / 100);
    }
    
    if (coupon.maxDiscountAmount != null && discount > coupon.maxDiscountAmount!) {
      discount = coupon.maxDiscountAmount!;
    }
    
    return discount;
  }
}