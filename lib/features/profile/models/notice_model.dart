import 'dart:convert';

enum NoticeType {
  general('GENERAL', '일반공지'),
  system('SYSTEM', '시스템공지'),
  event('EVENT', '이벤트'),
  maintenance('MAINTENANCE', '점검공지'),
  update('UPDATE', '업데이트'),
  policy('POLICY', '정책변경');

  const NoticeType(this.value, this.displayName);
  final String value;
  final String displayName;

  static NoticeType fromString(String value) {
    return NoticeType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => NoticeType.general,
    );
  }
}

enum NoticeStatus {
  active('ACTIVE', '게시중'),
  inactive('INACTIVE', '게시종료'),
  scheduled('SCHEDULED', '게시예정');

  const NoticeStatus(this.value, this.displayName);
  final String value;
  final String displayName;

  static NoticeStatus fromString(String value) {
    return NoticeStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => NoticeStatus.active,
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
  final NoticeStatus status;
  final bool isPinned;
  final bool isImportant;
  final int viewCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? publishedAt;
  final DateTime? expiredAt;
  final List<NoticeAttachment> attachments;
  final String? thumbnailUrl;

  Notice({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    required this.status,
    this.isPinned = false,
    this.isImportant = false,
    this.viewCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.publishedAt,
    this.expiredAt,
    this.attachments = const [],
    this.thumbnailUrl,
  });

  String get typeDisplayName => type.displayName;
  String get statusDisplayName => status.displayName;

  bool get hasAttachments => attachments.isNotEmpty;
  bool get hasThumbnail => thumbnailUrl != null && thumbnailUrl!.isNotEmpty;

  String get formattedDate {
    final date = publishedAt ?? createdAt;
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  String get formattedDateTime {
    final date = publishedAt ?? createdAt;
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  bool get isActive {
    final now = DateTime.now();
    if (status != NoticeStatus.active) return false;
    if (publishedAt != null && publishedAt!.isAfter(now)) return false;
    if (expiredAt != null && expiredAt!.isBefore(now)) return false;
    return true;
  }

  factory Notice.fromJson(Map<String, dynamic> json) {
    return Notice(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      type: NoticeType.fromString(json['type']?.toString() ?? ''),
      status: NoticeStatus.fromString(json['status']?.toString() ?? ''),
      isPinned: json['isPinned'] ?? false,
      isImportant: json['isImportant'] ?? false,
      viewCount: json['viewCount'] ?? 0,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'].toString())
          : null,
      expiredAt: json['expiredAt'] != null
          ? DateTime.tryParse(json['expiredAt'].toString())
          : null,
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((attachment) => NoticeAttachment.fromJson(attachment))
          .toList() ?? [],
      thumbnailUrl: json['thumbnailUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'type': type.value,
      'status': status.value,
      'isPinned': isPinned,
      'isImportant': isImportant,
      'viewCount': viewCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'publishedAt': publishedAt?.toIso8601String(),
      'expiredAt': expiredAt?.toIso8601String(),
      'attachments': attachments.map((attachment) => attachment.toJson()).toList(),
      'thumbnailUrl': thumbnailUrl,
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}