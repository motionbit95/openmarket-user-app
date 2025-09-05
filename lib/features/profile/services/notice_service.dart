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
      var uri = Uri.parse('$baseUrl/notices');
      
      Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      if (type != null) {
        queryParams['type'] = type.value;
      }
      
      if (searchKeyword != null && searchKeyword.isNotEmpty) {
        queryParams['search'] = searchKeyword;
      }
      
      if (isPinned != null) {
        queryParams['isPinned'] = isPinned.toString();
      }
      
      if (isImportant != null) {
        queryParams['isImportant'] = isImportant.toString();
      }
      
      uri = uri.replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> notices = data['notices'] ?? [];
        return notices.map((json) => Notice.fromJson(json)).toList();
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
        Uri.parse('$baseUrl/notices/pinned?limit=$limit'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Notice.fromJson(json)).toList();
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
        Uri.parse('$baseUrl/notices/important?limit=$limit'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Notice.fromJson(json)).toList();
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
      final response = await http.patch(
        Uri.parse('$baseUrl/notices/$noticeId/view'),
        headers: {'Content-Type': 'application/json'},
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<NoticeType>> getNoticeTypes() async {
    try {
      // Return predefined notice types for now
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
        Uri.parse('$baseUrl/notices/type-counts'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data.map((key, value) => MapEntry(key, value as int));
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
}