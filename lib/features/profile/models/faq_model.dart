enum FaqType {
  general('GENERAL', '일반'),
  order('ORDER', '주문/결제'),
  delivery('DELIVERY', '배송'),
  refund('REFUND', '취소/환불'),
  product('PRODUCT', '상품'),
  account('ACCOUNT', '계정'),
  etc('ETC', '기타');

  const FaqType(this.code, this.displayName);
  final String code;
  final String displayName;

  static FaqType fromCode(String code) {
    return FaqType.values.firstWhere(
      (type) => type.code == code,
      orElse: () => FaqType.general,
    );
  }
}

class Faq {
  final String id;
  final String type;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  Faq({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Faq.fromJson(Map<String, dynamic> json) {
    return Faq(
      id: json['id']?.toString() ?? '',
      type: json['type'] ?? 'GENERAL',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  FaqType get faqType => FaqType.fromCode(type);

  String get formattedDate {
    return '${updatedAt.year}.${updatedAt.month.toString().padLeft(2, '0')}.${updatedAt.day.toString().padLeft(2, '0')}';
  }
}