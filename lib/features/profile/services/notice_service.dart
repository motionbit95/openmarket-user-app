import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/notice_model.dart';

class NoticeService {
  static const String _baseUrl = ApiConstants.baseUrl;

  Future<List<Notice>> getUserNotices() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/notices/user'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Notice.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load notices: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Notice> getNoticeById(String noticeId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/notices/$noticeId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Notice.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        throw Exception('Notice not found');
      } else {
        throw Exception('Failed to load notice: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<dynamic>> getNoticeAttachments(String noticeId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/notices/$noticeId/attachments'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load attachments: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}