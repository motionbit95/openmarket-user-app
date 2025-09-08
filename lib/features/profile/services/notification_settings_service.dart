import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification_settings_model.dart';

class NotificationSettingsService {
  static const String _settingsKey = 'notification_settings';

  Future<NotificationSettings> getNotificationSettings(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString('${_settingsKey}_$userId');
      
      if (settingsJson == null) {
        return NotificationSettings();
      }
      
      final data = jsonDecode(settingsJson);
      return NotificationSettings.fromJson(data);
    } catch (e) {
      return NotificationSettings();
    }
  }

  Future<bool> saveNotificationSettings(String userId, NotificationSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = jsonEncode(settings.toJson());
      await prefs.setString('${_settingsKey}_$userId', settingsJson);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateOrderNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(orderNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updatePromotionNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(promotionNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateDeliveryNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(deliveryNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateSystemNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(systemNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateEmailNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(emailNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateSmsNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(smsNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updatePushNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(pushNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateNightTimeNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(nightTimeNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateQuietHours(String userId, TimeOfDay? start, TimeOfDay? end) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(
        quietHourStart: start,
        quietHourEnd: end,
      );
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateMarketingConsent(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(marketingConsent: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateEventNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(eventNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateReviewNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(reviewNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateInquiryNotifications(String userId, bool enabled) async {
    try {
      final settings = await getNotificationSettings(userId);
      final updatedSettings = settings.copyWith(inquiryNotifications: enabled);
      return await saveNotificationSettings(userId, updatedSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> resetToDefault(String userId) async {
    try {
      final defaultSettings = NotificationSettings();
      return await saveNotificationSettings(userId, defaultSettings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> enableAllNotifications(String userId) async {
    try {
      final settings = NotificationSettings(
        orderNotifications: true,
        promotionNotifications: true,
        deliveryNotifications: true,
        systemNotifications: true,
        emailNotifications: true,
        smsNotifications: true,
        pushNotifications: true,
        nightTimeNotifications: false,
        marketingConsent: true,
        eventNotifications: true,
        reviewNotifications: true,
        inquiryNotifications: true,
      );
      return await saveNotificationSettings(userId, settings);
    } catch (e) {
      return false;
    }
  }

  Future<bool> disableAllNotifications(String userId) async {
    try {
      final settings = NotificationSettings(
        orderNotifications: false,
        promotionNotifications: false,
        deliveryNotifications: false,
        systemNotifications: false,
        emailNotifications: false,
        smsNotifications: false,
        pushNotifications: false,
        nightTimeNotifications: false,
        marketingConsent: false,
        eventNotifications: false,
        reviewNotifications: false,
        inquiryNotifications: false,
      );
      return await saveNotificationSettings(userId, settings);
    } catch (e) {
      return false;
    }
  }
}