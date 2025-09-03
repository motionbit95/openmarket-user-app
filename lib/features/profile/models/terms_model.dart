enum TermsType {
  service('service', '서비스 이용약관'),
  privacy('privacy', '개인정보처리방침'),
  marketing('marketing', '마케팅 수신동의'),
  location('location', '위치기반서비스 이용약관'),
  thirdParty('third_party', '제3자 정보제공 동의');

  const TermsType(this.code, this.displayName);
  final String code;
  final String displayName;

  static TermsType fromCode(String code) {
    return TermsType.values.firstWhere(
      (type) => type.code == code,
      orElse: () => TermsType.service,
    );
  }
}

class Terms {
  final String id;
  final String type;
  final String title;
  final String content;
  final DateTime effectiveDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  Terms({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    required this.effectiveDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Terms.fromJson(Map<String, dynamic> json) {
    return Terms(
      id: json['id']?.toString() ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      effectiveDate: DateTime.parse(json['effective_date'] ?? json['effectiveDate'] ?? DateTime.now().toIso8601String()),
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
      'effective_date': effectiveDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  TermsType get termsType => TermsType.fromCode(type);

  String get formattedEffectiveDate {
    return '${effectiveDate.year}년 ${effectiveDate.month}월 ${effectiveDate.day}일부터 적용';
  }

  String get formattedUpdatedDate {
    return '${updatedAt.year}.${updatedAt.month.toString().padLeft(2, '0')}.${updatedAt.day.toString().padLeft(2, '0')} 최종 수정';
  }
}