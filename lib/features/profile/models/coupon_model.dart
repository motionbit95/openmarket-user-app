import 'dart:convert';

enum CouponType {
  discount('DISCOUNT', '할인쿠폰'),
  freeShipping('FREE_SHIPPING', '무료배송'),
  cashback('CASHBACK', '적립쿠폰');

  const CouponType(this.value, this.displayName);
  final String value;
  final String displayName;

  static CouponType fromString(String value) {
    return CouponType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => CouponType.discount,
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
  final String name;
  final String description;
  final CouponType type;
  final CouponStatus status;
  final double? discountAmount;
  final int? discountPercent;
  final double? minOrderAmount;
  final double? maxDiscountAmount;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final DateTime? usedAt;
  final String? usedOrderId;

  Coupon({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.status,
    this.discountAmount,
    this.discountPercent,
    this.minOrderAmount,
    this.maxDiscountAmount,
    required this.issuedAt,
    required this.expiresAt,
    this.usedAt,
    this.usedOrderId,
  });

  String get formattedDiscountAmount {
    if (discountAmount != null) {
      return '${discountAmount!.toInt().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]},',
      )}원';
    }
    return '';
  }

  String get formattedMinOrderAmount {
    if (minOrderAmount != null) {
      return '${minOrderAmount!.toInt().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]},',
      )}원';
    }
    return '';
  }

  String get formattedMaxDiscountAmount {
    if (maxDiscountAmount != null) {
      return '${maxDiscountAmount!.toInt().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]},',
      )}원';
    }
    return '';
  }

  String get discountText {
    if (type == CouponType.freeShipping) {
      return '무료배송';
    }
    
    if (discountAmount != null) {
      return '$formattedDiscountAmount 할인';
    }
    
    if (discountPercent != null) {
      return '$discountPercent% 할인';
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
    return '${expiresAt.year}.${expiresAt.month.toString().padLeft(2, '0')}.${expiresAt.day.toString().padLeft(2, '0')}';
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isUsed => status == CouponStatus.used;
  bool get isAvailable => status == CouponStatus.available && !isExpired;

  int get daysUntilExpiry {
    if (isExpired) return 0;
    return expiresAt.difference(DateTime.now()).inDays;
  }

  String get expiryStatusText {
    if (isExpired) return '기간만료';
    final days = daysUntilExpiry;
    if (days == 0) return '오늘까지';
    if (days <= 3) return 'D-$days';
    return '$formattedExpiresAt까지';
  }

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      type: CouponType.fromString(json['type']?.toString() ?? ''),
      status: CouponStatus.fromString(json['status']?.toString() ?? ''),
      discountAmount: (json['discountAmount'] as num?)?.toDouble(),
      discountPercent: json['discountPercent'],
      minOrderAmount: (json['minOrderAmount'] as num?)?.toDouble(),
      maxDiscountAmount: (json['maxDiscountAmount'] as num?)?.toDouble(),
      issuedAt: DateTime.tryParse(json['issuedAt']?.toString() ?? '') ?? DateTime.now(),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? '') ?? DateTime.now(),
      usedAt: json['usedAt'] != null ? DateTime.tryParse(json['usedAt'].toString()) : null,
      usedOrderId: json['usedOrderId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.value,
      'status': status.value,
      'discountAmount': discountAmount,
      'discountPercent': discountPercent,
      'minOrderAmount': minOrderAmount,
      'maxDiscountAmount': maxDiscountAmount,
      'issuedAt': issuedAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'usedAt': usedAt?.toIso8601String(),
      'usedOrderId': usedOrderId,
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}