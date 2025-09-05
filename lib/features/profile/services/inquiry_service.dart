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
      var uri = Uri.parse('$baseUrl/inquiries/user/$userId');
      
      Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      if (status != null) {
        queryParams['status'] = status.value;
      }
      
      if (category != null) {
        queryParams['category'] = category.value;
      }
      
      uri = uri.replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> inquiries = data['inquiries'] ?? [];
        return inquiries.map((json) => Inquiry.fromJson(json)).toList();
      } else {
        throw Exception('문의 내역을 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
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
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('문의 정보를 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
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
      throw Exception('문의 삭제 실패: $e');
    }
  }

  Future<Map<String, int>> getInquiryStatusCounts(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/inquiries/user/$userId/status-counts'),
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

  Future<List<InquiryCategory>> getInquiryCategories() async {
    try {
      // Return predefined categories for now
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