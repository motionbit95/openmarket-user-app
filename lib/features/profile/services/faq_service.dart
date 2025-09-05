import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/faq_model.dart';

class FAQService {
  static const String baseUrl = ApiConstants.baseUrl;

  Future<List<FAQ>> getAllFAQs({
    String? category,
    String? searchKeyword,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl/faqs');
      
      Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      
      if (searchKeyword != null && searchKeyword.isNotEmpty) {
        queryParams['search'] = searchKeyword;
      }
      
      uri = uri.replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> faqs = data['faqs'] ?? [];
        return faqs.map((json) => FAQ.fromJson(json)).toList();
      } else {
        throw Exception('FAQ를 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<List<FAQ>> getPopularFAQs({int limit = 10}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/faqs/popular?limit=$limit'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => FAQ.fromJson(json)).toList();
      } else {
        throw Exception('인기 FAQ를 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<List<FAQCategory>> getFAQCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/faqs/categories'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => FAQCategory.fromJson(json)).toList();
      } else {
        throw Exception('FAQ 카테고리를 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<FAQ?> getFAQById(String faqId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/faqs/$faqId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return FAQ.fromJson(data);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('FAQ를 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<bool> incrementViewCount(String faqId) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/faqs/$faqId/view'),
        headers: {'Content-Type': 'application/json'},
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}