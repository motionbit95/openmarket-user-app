import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/inquiry_model.dart';

class InquiryService {
  static const String _baseUrl = ApiConstants.baseUrl;

  Future<List<Inquiry>> getUserInquiries(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/inquiries/user/$userId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Inquiry.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Failed to load inquiries: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Inquiry> getInquiryById(String inquiryId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/inquiries/$inquiryId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Inquiry.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        throw Exception('Inquiry not found');
      } else {
        throw Exception('Failed to load inquiry: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<InquiryAttachment>> getInquiryAttachments(String inquiryId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/inquiries/$inquiryId/attachments'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => InquiryAttachment.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  Future<Inquiry> createInquiry({
    required String senderId,
    required String title,
    required String content,
    String senderType = 'user',
    String status = '접수',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/inquiries'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'senderId': int.parse(senderId),
          'senderType': senderType,
          'title': title,
          'content': content,
          'status': status,
        }),
      );

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        return Inquiry.fromJson(jsonData);
      } else {
        throw Exception('Failed to create inquiry: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Inquiry> updateInquiry({
    required String inquiryId,
    String? title,
    String? content,
    String? status,
  }) async {
    try {
      final Map<String, dynamic> updateData = {};
      if (title != null) updateData['title'] = title;
      if (content != null) updateData['content'] = content;
      if (status != null) updateData['status'] = status;

      final response = await http.put(
        Uri.parse('$_baseUrl/inquiries/$inquiryId'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(updateData),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Inquiry.fromJson(jsonData);
      } else {
        throw Exception('Failed to update inquiry: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<bool> deleteInquiry(String inquiryId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/inquiries/$inquiryId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Failed to delete inquiry: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}