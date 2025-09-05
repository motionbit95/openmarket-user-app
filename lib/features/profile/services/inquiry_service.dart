import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/inquiry_model.dart';

class InquiryService {
  static const String baseUrl = ApiConstants.baseUrl;

  Future<List<Inquiry>> getUserInquiries(
    String userId, {
    InquiryStatus? status,
    InquiryCategory? category,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/inquiries/user/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Inquiry.fromJson(json)).toList();
      } else {
        // Return empty list instead of throwing exception for now
        return [];
      }
    } catch (e) {
      // Return empty list instead of throwing exception for now
      return [];
    }
  }

  Future<Inquiry?> getInquiryById(String inquiryId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/inquiries/$inquiryId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Inquiry.fromJson(data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<Inquiry> createInquiry(CreateInquiryRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/inquiries'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 201) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Inquiry.fromJson(data);
      } else {
        throw Exception('문의 등록에 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<bool> deleteInquiry(String inquiryId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/inquiries/$inquiryId'),
        headers: {'Content-Type': 'application/json'},
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, int>> getInquiryStatusCounts(String userId) async {
    try {
      // Return empty map for now since backend doesn't support this
      return {};
    } catch (e) {
      return {};
    }
  }

  Future<List<InquiryAttachment>> getInquiryAttachments(String inquiryId) async {
    try {
      // Backend doesn't have attachments, return empty list
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<InquiryCategory>> getInquiryCategories() async {
    try {
      // Return predefined categories
      return [
        InquiryCategory.general,
        InquiryCategory.product,
        InquiryCategory.order,
        InquiryCategory.payment,
        InquiryCategory.account,
        InquiryCategory.technical,
        InquiryCategory.other,
      ];
    } catch (e) {
      return [];
    }
  }

  String formatInquiryDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  String formatInquiryDateTime(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}