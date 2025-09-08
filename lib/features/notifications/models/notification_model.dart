import 'package:flutter/material.dart';

enum NotificationType {
  order('주문'),
  promotion('프로모션'),
  system('시스템'),
  delivery('배송');

  const NotificationType(this.displayName);
  final String displayName;
}

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final Map<String, dynamic>? data;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.data,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    DateTime? createdAt,
    bool? isRead,
    Map<String, dynamic>? data,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
    );
  }

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 0) {
      return '${difference.inDays}일 전';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}시간 전';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}분 전';
    } else {
      return '방금 전';
    }
  }

  IconData get icon {
    switch (type) {
      case NotificationType.order:
        return Icons.shopping_bag_outlined;
      case NotificationType.promotion:
        return Icons.local_offer_outlined;
      case NotificationType.system:
        return Icons.info_outline;
      case NotificationType.delivery:
        return Icons.local_shipping_outlined;
    }
  }

  Color get color {
    switch (type) {
      case NotificationType.order:
        return const Color(0xFF2196F3);
      case NotificationType.promotion:
        return const Color(0xFFFF5722);
      case NotificationType.system:
        return const Color(0xFF9E9E9E);
      case NotificationType.delivery:
        return const Color(0xFF4CAF50);
    }
  }
}