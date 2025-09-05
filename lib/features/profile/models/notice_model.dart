import 'dart:convert';

enum NoticeType {
  general('general', '일반공지'),
  system('system', '시스템공지'),
  event('event', '이벤트'),
  maintenance('maintenance', '점검공지'),
  update('update', '업데이트'),
  policy('policy', '정책변경'),
  user('USER', '사용자공지'); // Backend uses 'USER' type

  const NoticeType(this.value, this.displayName);
  final String value;
  final String displayName;

  static NoticeType fromString(String value) {
    return NoticeType.values.firstWhere(
      (type) => type.value.toLowerCase() == value.toLowerCase(),
      orElse: () => NoticeType.user,
    );
  }
}

class NoticeAttachment {
  final String id;
  final String fileName;
  final String fileUrl;
  final int fileSize;
  final String fileType;

  NoticeAttachment({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.fileSize,
    required this.fileType,
  });

  String get formattedFileSize {
    if (fileSize < 1024) {
      return '${fileSize}B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)}KB';
    } else {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB';
    }
  }

  factory NoticeAttachment.fromJson(Map<String, dynamic> json) {
    return NoticeAttachment(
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

class Notice {
  final String id;
  final String title;
  final String content;
  final NoticeType type;
  final bool isPinned;
  final int viewCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<NoticeAttachment> attachments;

  Notice({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    this.isPinned = false,
    this.viewCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.attachments = const [],
  });

  String get typeDisplayName => type.displayName;
  
  // For compatibility, always return false since backend doesn't have this
  bool get isImportant => false;

  bool get hasAttachments => attachments.isNotEmpty;

  String get formattedDate {
    return '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')}';
  }

  String get formattedDateTime {
    return '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')} ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  factory Notice.fromJson(Map<String, dynamic> json) {
    return Notice(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      type: NoticeType.fromString(json['type']?.toString() ?? 'USER'),
      isPinned: json['is_pinned'] ?? false,
      viewCount: json['view_count'] ?? 0,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((attachment) => NoticeAttachment.fromJson(attachment))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'type': type.value,
      'is_pinned': isPinned,
      'view_count': viewCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'attachments': attachments.map((attachment) => attachment.toJson()).toList(),
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}