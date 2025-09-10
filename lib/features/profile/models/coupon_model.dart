import 'dart:convert';

enum CouponType {
  amount('amount', '금액할인'),
  percent('percent', '비율할인'), 
  freeShipping('freeShipping', '무료배송'),
  all('ALL', '전체상품');

  const CouponType(this.value, this.displayName);
  final String value;
  final String displayName;

  static CouponType fromString(String value) {
    return CouponType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => CouponType.all,
    );
  }
}

enum CouponStatus {
  available('AVAILABLE', '사용가능'),
  used('USED', '사용완료'),
  expired('EXPIRED', '기간만료'),
  disabled('DISABLED', '사용불가');

  const CouponStatus(this.value, this.displayName);
  final String value;
  final String displayName;

  static CouponStatus fromString(String value) {
    return CouponStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => CouponStatus.available,
    );
  }
}

class Coupon {
  final String id;
  final String title;
  final String content;
  final CouponType couponType;
  final int discountAmount;
  final String discountMode; // "amount" or "percent"
  final int? discountMax;
  final int? minOrderAmount;
  final int totalCount;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? availableDate;
  final String issuedBy;
  final String? issuedPartnerId;
  final String validityType;
  final int? validityDays;
  final DateTime? validFrom;
  final DateTime? validTo;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // 클라이언트에서만 사용하는 상태 (API에서는 별도 관리)
  final CouponStatus status;
  final DateTime? usedAt;
  final String? usedOrderId;

  Coupon({
    required this.id,
    required this.title,
    required this.content,
    required this.couponType,
    required this.discountAmount,
    required this.discountMode,
    this.discountMax,
    this.minOrderAmount,
    required this.totalCount,
    required this.startDate,
    required this.endDate,
    this.availableDate,
    required this.issuedBy,
    this.issuedPartnerId,
    required this.validityType,
    this.validityDays,
    this.validFrom,
    this.validTo,
    required this.createdAt,
    required this.updatedAt,
    this.status = CouponStatus.available,
    this.usedAt,
    this.usedOrderId,
  });

  String get name => title;
  String get description => content;

  String get formattedDiscountAmount {
    return '${discountAmount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    )}원';
  }

  String get formattedMinOrderAmount {
    if (minOrderAmount != null) {
      return '${minOrderAmount!.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]},',
      )}원';
    }
    return '';
  }

  String get formattedMaxDiscountAmount {
    if (discountMax != null) {
      return '${discountMax!.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]},',
      )}원';
    }
    return '';
  }

  String get discountText {
    if (couponType == CouponType.freeShipping) {
      return '무료배송';
    }
    
    if (discountMode == 'amount') { // 금액 할인
      return '$formattedDiscountAmount 할인';
    } else if (discountMode == 'percent') { // 비율 할인
      return '$discountAmount% 할인';
    }
    
    return '할인';
  }

  String get conditionText {
    if (minOrderAmount != null) {
      return '$formattedMinOrderAmount 이상 주문시';
    }
    return '제한없음';
  }

  String get formattedExpiresAt {
    return '${endDate.year}.${endDate.month.toString().padLeft(2, '0')}.${endDate.day.toString().padLeft(2, '0')}';
  }

  bool get isExpired => DateTime.now().isAfter(endDate);
  bool get isUsed => status == CouponStatus.used;
  bool get isAvailable => status == CouponStatus.available && !isExpired && DateTime.now().isAfter(startDate);

  int get daysUntilExpiry {
    if (isExpired) return 0;
    return endDate.difference(DateTime.now()).inDays;
  }

  String get expiryStatusText {
    if (isExpired) return '기간만료';
    final days = daysUntilExpiry;
    if (days == 0) return '오늘까지';
    if (days <= 3) return 'D-$days';
    return '$formattedExpiresAt까지';
  }

  CouponType get type => couponType;

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      couponType: CouponType.fromString(json['coupon_type']?.toString() ?? 'ALL'),
      discountAmount: json['discount_amount'] ?? 0,
      discountMode: json['discount_mode']?.toString() ?? 'percent',
      discountMax: json['discount_max'],
      minOrderAmount: json['min_order_amount'],
      totalCount: json['total_count'] ?? 0,
      startDate: DateTime.tryParse(json['start_date']?.toString() ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['end_date']?.toString() ?? '') ?? DateTime.now(),
      availableDate: json['available_date'] != null ? DateTime.tryParse(json['available_date'].toString()) : null,
      issuedBy: json['issued_by']?.toString() ?? '',
      issuedPartnerId: json['issued_partner_id']?.toString(),
      validityType: json['validity_type']?.toString() ?? '',
      validityDays: json['validity_days'],
      validFrom: json['valid_from'] != null ? DateTime.tryParse(json['valid_from'].toString()) : null,
      validTo: json['valid_to'] != null ? DateTime.tryParse(json['valid_to'].toString()) : null,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      status: CouponStatus.available, // Default status, should be determined by client logic
      usedAt: null, // Client-side tracking
      usedOrderId: null, // Client-side tracking
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'coupon_type': couponType.value,
      'discount_amount': discountAmount,
      'discount_mode': discountMode,
      'discount_max': discountMax,
      'min_order_amount': minOrderAmount,
      'total_count': totalCount,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'available_date': availableDate?.toIso8601String(),
      'issued_by': issuedBy,
      'issued_partner_id': issuedPartnerId,
      'validity_type': validityType,
      'validity_days': validityDays,
      'valid_from': validFrom?.toIso8601String(),
      'valid_to': validTo?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      // Client-side fields (not sent to API)
      'status': status.value,
      'usedAt': usedAt?.toIso8601String(),
      'usedOrderId': usedOrderId,
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}