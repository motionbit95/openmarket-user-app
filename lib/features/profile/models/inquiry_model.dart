enum InquiryStatus {
  received('접수', '문의가 접수되었습니다.'),
  processing('처리중', '문의를 확인하고 있습니다.'),
  completed('완료', '답변이 완료되었습니다.');

  const InquiryStatus(this.displayName, this.description);
  final String displayName;
  final String description;

  static InquiryStatus fromString(String status) {
    switch (status) {
      case '처리중':
        return InquiryStatus.processing;
      case '완료':
        return InquiryStatus.completed;
      case '접수':
      default:
        return InquiryStatus.received;
    }
  }
}

enum SenderType {
  user('user', '사용자'),
  seller('seller', '판매자'),
  admin('admin', '관리자');

  const SenderType(this.code, this.displayName);
  final String code;
  final String displayName;

  static SenderType fromCode(String code) {
    return SenderType.values.firstWhere(
      (type) => type.code == code,
      orElse: () => SenderType.user,
    );
  }
}

class InquiryAttachment {
  final String id;
  final String name;
  final String url;
  final int size;
  final DateTime createdAt;

  InquiryAttachment({
    required this.id,
    required this.name,
    required this.url,
    required this.size,
    required this.createdAt,
  });

  factory InquiryAttachment.fromJson(Map<String, dynamic> json) {
    return InquiryAttachment(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      url: json['url'] ?? '',
      size: json['size'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  String get formattedSize {
    if (size < 1024) return '${size}B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)}KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)}MB';
  }
}

class Inquiry {
  final String id;
  final String senderId;
  final String senderType;
  final String title;
  final String content;
  final String? answer;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<InquiryAttachment> attachments;

  Inquiry({
    required this.id,
    required this.senderId,
    required this.senderType,
    required this.title,
    required this.content,
    this.answer,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.attachments = const [],
  });

  factory Inquiry.fromJson(Map<String, dynamic> json) {
    return Inquiry(
      id: json['id']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      senderType: json['senderType'] ?? 'user',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      answer: json['answer'],
      status: json['status'] ?? '접수',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      attachments: (json['attachments'] as List<dynamic>?)
              ?.map((a) => InquiryAttachment.fromJson(a))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderType': senderType,
      'title': title,
      'content': content,
      'answer': answer,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  InquiryStatus get inquiryStatus => InquiryStatus.fromString(status);
  SenderType get sender => SenderType.fromCode(senderType);

  bool get hasAnswer => answer != null && answer!.isNotEmpty;
  bool get isCompleted => inquiryStatus == InquiryStatus.completed;
  bool get hasAttachments => attachments.isNotEmpty;

  String get formattedCreatedAt {
    return '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')}';
  }

  String get formattedUpdatedAt {
    return '${updatedAt.year}.${updatedAt.month.toString().padLeft(2, '0')}.${updatedAt.day.toString().padLeft(2, '0')}';
  }
}