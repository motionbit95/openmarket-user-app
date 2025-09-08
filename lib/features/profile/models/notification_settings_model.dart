import 'dart:convert';
import 'package:flutter/material.dart' as flutter;

class NotificationSettings {
  final bool orderNotifications;
  final bool promotionNotifications;
  final bool deliveryNotifications;
  final bool systemNotifications;
  final bool emailNotifications;
  final bool smsNotifications;
  final bool pushNotifications;
  final bool nightTimeNotifications;
  final flutter.TimeOfDay? quietHourStart;
  final flutter.TimeOfDay? quietHourEnd;
  final bool marketingConsent;
  final bool eventNotifications;
  final bool reviewNotifications;
  final bool inquiryNotifications;

  NotificationSettings({
    this.orderNotifications = true,
    this.promotionNotifications = true,
    this.deliveryNotifications = true,
    this.systemNotifications = true,
    this.emailNotifications = false,
    this.smsNotifications = false,
    this.pushNotifications = true,
    this.nightTimeNotifications = false,
    this.quietHourStart,
    this.quietHourEnd,
    this.marketingConsent = false,
    this.eventNotifications = false,
    this.reviewNotifications = true,
    this.inquiryNotifications = true,
  });

  NotificationSettings copyWith({
    bool? orderNotifications,
    bool? promotionNotifications,
    bool? deliveryNotifications,
    bool? systemNotifications,
    bool? emailNotifications,
    bool? smsNotifications,
    bool? pushNotifications,
    bool? nightTimeNotifications,
    flutter.TimeOfDay? quietHourStart,
    flutter.TimeOfDay? quietHourEnd,
    bool? marketingConsent,
    bool? eventNotifications,
    bool? reviewNotifications,
    bool? inquiryNotifications,
  }) {
    return NotificationSettings(
      orderNotifications: orderNotifications ?? this.orderNotifications,
      promotionNotifications: promotionNotifications ?? this.promotionNotifications,
      deliveryNotifications: deliveryNotifications ?? this.deliveryNotifications,
      systemNotifications: systemNotifications ?? this.systemNotifications,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      nightTimeNotifications: nightTimeNotifications ?? this.nightTimeNotifications,
      quietHourStart: quietHourStart ?? this.quietHourStart,
      quietHourEnd: quietHourEnd ?? this.quietHourEnd,
      marketingConsent: marketingConsent ?? this.marketingConsent,
      eventNotifications: eventNotifications ?? this.eventNotifications,
      reviewNotifications: reviewNotifications ?? this.reviewNotifications,
      inquiryNotifications: inquiryNotifications ?? this.inquiryNotifications,
    );
  }

  String get formattedQuietHours {
    if (quietHourStart == null || quietHourEnd == null) {
      return '설정안함';
    }
    return '${_formatTime(quietHourStart!)} - ${_formatTime(quietHourEnd!)}';
  }

  String _formatTime(flutter.TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    flutter.TimeOfDay? parseTime(String? timeString) {
      if (timeString == null) return null;
      final parts = timeString.split(':');
      if (parts.length != 2) return null;
      
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      
      if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
        return null;
      }
      
      return flutter.TimeOfDay(hour: hour, minute: minute);
    }

    return NotificationSettings(
      orderNotifications: json['orderNotifications'] ?? true,
      promotionNotifications: json['promotionNotifications'] ?? true,
      deliveryNotifications: json['deliveryNotifications'] ?? true,
      systemNotifications: json['systemNotifications'] ?? true,
      emailNotifications: json['emailNotifications'] ?? false,
      smsNotifications: json['smsNotifications'] ?? false,
      pushNotifications: json['pushNotifications'] ?? true,
      nightTimeNotifications: json['nightTimeNotifications'] ?? false,
      quietHourStart: parseTime(json['quietHourStart']),
      quietHourEnd: parseTime(json['quietHourEnd']),
      marketingConsent: json['marketingConsent'] ?? false,
      eventNotifications: json['eventNotifications'] ?? false,
      reviewNotifications: json['reviewNotifications'] ?? true,
      inquiryNotifications: json['inquiryNotifications'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    String? timeToString(flutter.TimeOfDay? time) {
      if (time == null) return null;
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }

    return {
      'orderNotifications': orderNotifications,
      'promotionNotifications': promotionNotifications,
      'deliveryNotifications': deliveryNotifications,
      'systemNotifications': systemNotifications,
      'emailNotifications': emailNotifications,
      'smsNotifications': smsNotifications,
      'pushNotifications': pushNotifications,
      'nightTimeNotifications': nightTimeNotifications,
      'quietHourStart': timeToString(quietHourStart),
      'quietHourEnd': timeToString(quietHourEnd),
      'marketingConsent': marketingConsent,
      'eventNotifications': eventNotifications,
      'reviewNotifications': reviewNotifications,
      'inquiryNotifications': inquiryNotifications,
    };
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}