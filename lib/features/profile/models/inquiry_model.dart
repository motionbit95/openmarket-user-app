import 'dart:convert';

enum InquiryStatus {
  pending('접수', '접수'),
  processing('처리중', '처리중'),
  completed('완료', '완료');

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
  bool get hasAnswer => replies.isNotEmpty;
  bool get isCompleted => status == InquiryStatus.completed;
  InquiryStatus get inquiryStatus => status;
  String? get answer => replies.isNotEmpty ? replies.first.content : null;

  String get formattedDate {
    return '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')}';
  }

  String get formattedDateTime {
    return '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')} ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  String get formattedCreatedAt {
    return '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')} ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  String get formattedUpdatedAt {
    return '${updatedAt.year}.${updatedAt.month.toString().padLeft(2, '0')}.${updatedAt.day.toString().padLeft(2, '0')} ${updatedAt.hour.toString().padLeft(2, '0')}:${updatedAt.minute.toString().padLeft(2, '0')}';
  }

  factory Inquiry.fromJson(Map<String, dynamic> json) {
    return Inquiry(
      id: json['id']?.toString() ?? '',
      userId: json['senderId']?.toString() ?? '', // Backend uses 'senderId'
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      category: InquiryCategory.general, // Backend doesn't have category, use default
      status: InquiryStatus.fromString(json['status']?.toString() ?? ''),
      email: json['senderInfo']?['email']?.toString(),
      phone: json['phone']?.toString(),
      isSecret: json['isSecret'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      replies: json['answer'] != null ? [
        InquiryReply(
          id: '1',
          inquiryId: json['id']?.toString() ?? '',
          adminId: 'admin',
          adminName: '관리자',
          content: json['answer']?.toString() ?? '',
          createdAt: DateTime.tryParse(json['answeredAt']?.toString() ?? '') ?? DateTime.now(),
        )
      ] : [],
      attachments: [],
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

class InquiryAttachment {
  final String id;
  final String fileName;
  final String fileUrl;
  final int fileSize;
  final String fileType;

  InquiryAttachment({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.fileSize,
    required this.fileType,
  });

  String get name => fileName;
  String get formattedSize => formattedFileSize;

  String get formattedFileSize {
    if (fileSize < 1024) {
      return '${fileSize}B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)}KB';
    } else {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB';
    }
  }

  factory InquiryAttachment.fromJson(Map<String, dynamic> json) {
    return InquiryAttachment(
      id: json['id']?.toString() ?? '',
      fileName: json['fileName']?.toString() ?? '',
      fileUrl: json['fileUrl']?.toString() ?? '',
      fileSize: json['fileSize'] ?? 0,
      fileType: json['fileType']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'fileUrl': fileUrl,
      'fileSize': fileSize,
      'fileType': fileType,
    };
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