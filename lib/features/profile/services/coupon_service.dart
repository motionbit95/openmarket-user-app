import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/coupon_model.dart';
import '../../../shared/services/api_service.dart';

class CouponService {
  final ApiService _apiService;

  CouponService(this._apiService);

  Future<List<Coupon>> getUserCoupons(String userId, {CouponStatus? status}) async {
    try {
      final response = await _apiService.get('/coupons/user/$userId/available');
      
      if (response.statusCode == 200) {
        final List<dynamic> couponsJson = response.data;
        List<Coupon> coupons = couponsJson.map((json) => Coupon.fromJson(json)).toList();
        
        // Add client-side status logic since backend doesn't track usage per user
        coupons = coupons.map((coupon) {
          CouponStatus couponStatus;
          if (DateTime.now().isAfter(coupon.endDate)) {
            couponStatus = CouponStatus.expired;
          } else if (DateTime.now().isBefore(coupon.startDate)) {
            couponStatus = CouponStatus.disabled;
          } else {
            couponStatus = CouponStatus.available;
          }
          
          return Coupon(
            id: coupon.id,
            title: coupon.title,
            content: coupon.content,
            couponType: coupon.couponType,
            discountAmount: coupon.discountAmount,
            discountMode: coupon.discountMode,
            discountMax: coupon.discountMax,
            minOrderAmount: coupon.minOrderAmount,
            totalCount: coupon.totalCount,
            startDate: coupon.startDate,
            endDate: coupon.endDate,
            availableDate: coupon.availableDate,
            issuedBy: coupon.issuedBy,
            issuedPartnerId: coupon.issuedPartnerId,
            validityType: coupon.validityType,
            validityDays: coupon.validityDays,
            validFrom: coupon.validFrom,
            validTo: coupon.validTo,
            createdAt: coupon.createdAt,
            updatedAt: coupon.updatedAt,
            status: couponStatus,
            usedAt: null, // TODO: Get from user coupon usage table
            usedOrderId: null, // TODO: Get from user coupon usage table
          );
        }).toList();
        
        if (status != null) {
          coupons = coupons.where((coupon) => coupon.status == status).toList();
        }
        
        coupons.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return coupons;
      } else {
        throw Exception('쿠폰 조회 실패: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('쿠폰을 불러오는데 실패했습니다: $e');
    }
  }

  Future<Coupon?> getCouponById(String userId, String couponId) async {
    try {
      final response = await _apiService.get('/coupons/$couponId');
      
      if (response.statusCode == 200) {
        return Coupon.fromJson(response.data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<bool> useCoupon(String userId, String couponId, String orderId) async {
    try {
      // TODO: Implement API call to mark coupon as used
      // For now, this is a client-side operation that would need backend support
      // Example: await _apiService.post('/coupons/$couponId/use', data: {'userId': userId, 'orderId': orderId});
      
      await Future.delayed(const Duration(milliseconds: 300)); // Simulate API call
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
    
    if (coupon.couponType == CouponType.freeShipping) {
      return 0;
    }
    
    double discount = 0;
    
    if (coupon.discountMode == 'amount') { // Amount discount
      discount = coupon.discountAmount.toDouble();
    } else if (coupon.discountMode == 'percent') { // Percent discount
      discount = orderAmount * (coupon.discountAmount / 100);
    }
    
    if (coupon.discountMax != null && discount > coupon.discountMax!) {
      discount = coupon.discountMax!.toDouble();
    }
    
    return discount;
  }
}

// Provider for CouponService
final couponServiceProvider = Provider<CouponService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return CouponService(apiService);
});