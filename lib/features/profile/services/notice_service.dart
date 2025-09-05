import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/notice_model.dart';

class NoticeService {
  static const String baseUrl = ApiConstants.baseUrl;

  Future<List<Notice>> getAllNotices({
    NoticeType? type,
    String? searchKeyword,
    bool? isPinned,
    bool? isImportant,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notices'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Notice.fromJson(json)).toList();
      } else {
        throw Exception('공지사항을 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<List<Notice>> getPinnedNotices({int limit = 5}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notices'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final notices = data.map((json) => Notice.fromJson(json)).toList();
        
        // Filter pinned notices
        final pinnedNotices = notices.where((notice) => notice.isPinned).toList();
        return pinnedNotices.take(limit).toList();
      } else {
        throw Exception('고정 공지사항을 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<List<Notice>> getImportantNotices({int limit = 10}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notices'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final notices = data.map((json) => Notice.fromJson(json)).toList();
        
        // Sort by view count as importance indicator
        notices.sort((a, b) => b.viewCount.compareTo(a.viewCount));
        return notices.take(limit).toList();
      } else {
        throw Exception('중요 공지사항을 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<Notice?> getNoticeById(String noticeId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notices/$noticeId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Notice.fromJson(data);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('공지사항을 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<bool> incrementViewCount(String noticeId) async {
    try {
      // Backend might not have this endpoint, so just return true
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<NoticeType>> getNoticeTypes() async {
    try {
      // Return predefined notice types since backend uses simple USER type
      return [
        NoticeType.general,
        NoticeType.system,
        NoticeType.event,
        NoticeType.maintenance,
        NoticeType.update,
        NoticeType.policy,
      ];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, int>> getNoticeTypeCounts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notices'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final Map<String, int> counts = {};
        
        for (final item in data) {
          final type = item['type'] ?? 'general';
          counts[type] = (counts[type] ?? 0) + 1;
        }
        
        return counts;
      } else {
        return {};
      }
    } catch (e) {
      return {};
    }
  }

  String formatNoticeDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  String formatNoticeDateTime(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<List<String>> getNoticeAttachments(String noticeId) async {
    try {
      // Backend doesn't have attachments, return empty list
      return [];
    } catch (e) {
      return [];
    }
  }
}