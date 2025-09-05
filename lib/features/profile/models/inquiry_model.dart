import 'dart:convert';

enum InquiryStatus {
  pending('PENDING', '답변대기'),
  replied('REPLIED', '답변완료'),
  closed('CLOSED', '문의종료');

  const InquiryStatus(this.value, this.displayName);
  final String value;
  final String displayName;

  static InquiryStatus fromString(String value) {
    return InquiryStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => InquiryStatus.pending,
    );
  }
}

enum InquiryCategory {
  general('GENERAL', '일반문의'),
  product('PRODUCT', '상품문의'),
  order('ORDER', '주문/배송'),
  payment('PAYMENT', '결제/환불'),
  account('ACCOUNT', '계정문의'),
  technical('TECHNICAL', '기술지원'),
  other('OTHER', '기타');

  const InquiryCategory(this.value, this.displayName);
  final String value;
  final String displayName;

  static InquiryCategory fromString(String value) {
    return InquiryCategory.values.firstWhere(
      (category) => category.value == value,
      orElse: () => InquiryCategory.general,
    );
  }
}

class InquiryReply {
  final String id;
  final String inquiryId;
  final String content;
  final String adminId;
  final String adminName;
  final DateTime createdAt;

  InquiryReply({
    required this.id,
    required this.inquiryId,
    required this.content,
    required this.adminId,
    required this.adminName,
    required this.createdAt,
  });

  factory InquiryReply.fromJson(Map<String, dynamic> json) {
    return InquiryReply(
      id: json['id']?.toString() ?? '',
      inquiryId: json['inquiryId']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      adminId: json['adminId']?.toString() ?? '',
      adminName: json['adminName']?.toString() ?? '관리자',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inquiryId': inquiryId,
      'content': content,
      'adminId': adminId,
      'adminName': adminName,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class Inquiry {
  final String id;
  final String userId;
  final String title;
  final String content;
  final InquiryCategory category;
  final InquiryStatus status;
  final String? email;
  final String? phone;
  final bool isSecret;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<InquiryReply> replies;
  final List<String> attachments;

  Inquiry({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.category,
    required this.status,
    this.email,
    this.phone,
    this.isSecret = false,
    required this.createdAt,
    required this.updatedAt,
    this.replies = const [],
    this.attachments = const [],
  });

  String get statusDisplayName => status.displayName;
  String get categoryDisplayName => category.displayName;

  bool get hasReply => replies.isNotEmpty;

  String get formattedDate {
    return '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')}';
  }

  String get formattedDateTime {
    return '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')} ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  factory Inquiry.fromJson(Map<String, dynamic> json) {
    return Inquiry(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      category: InquiryCategory.fromString(json['category']?.toString() ?? ''),
      status: InquiryStatus.fromString(json['status']?.toString() ?? ''),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      isSecret: json['isSecret'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      replies: (json['replies'] as List<dynamic>?)
          ?.map((reply) => InquiryReply.fromJson(reply))
          .toList() ?? [],
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((attachment) => attachment.toString())
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'content': content,
      'category': category.value,
      'status': status.value,
      'email': email,
      'phone': phone,
      'isSecret': isSecret,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'replies': replies.map((reply) => reply.toJson()).toList(),
      'attachments': attachments,
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}

class CreateInquiryRequest {
  final String userId;
  final String title;
  final String content;
  final InquiryCategory category;
  final String? email;
  final String? phone;
  final bool isSecret;
  final List<String> attachments;

  CreateInquiryRequest({
    required this.userId,
    required this.title,
    required this.content,
    required this.category,
    this.email,
    this.phone,
    this.isSecret = false,
    this.attachments = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'title': title,
      'content': content,
      'category': category.value,
      'email': email,
      'phone': phone,
      'isSecret': isSecret,
      'attachments': attachments,
    };
  }
}