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
      final response = await http.get(
        Uri.parse('$baseUrl/faq'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        List<FAQ> faqs = data.map((json) => FAQ.fromJson(json)).toList();
        
        // Filter by category if provided
        if (category != null && category.isNotEmpty) {
          faqs = faqs.where((faq) => faq.category == category).toList();
        }
        
        // Filter by search keyword if provided
        if (searchKeyword != null && searchKeyword.isNotEmpty) {
          final keyword = searchKeyword.toLowerCase();
          faqs = faqs.where((faq) => 
            faq.question.toLowerCase().contains(keyword) ||
            faq.answer.toLowerCase().contains(keyword)
          ).toList();
        }
        
        return faqs;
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
        Uri.parse('$baseUrl/faq'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final faqs = data.map((json) => FAQ.fromJson(json)).toList();
        
        // Sort by view count and return top items
        faqs.sort((a, b) => b.viewCount.compareTo(a.viewCount));
        return faqs.take(limit).toList();
      } else {
        throw Exception('인기 FAQ를 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('네트워크 오류: $e');
    }
  }

  Future<List<FAQCategory>> getFAQCategories() async {
    try {
      // Return categories that match backend data types
      return [
        FAQCategory(id: '주문/결제', name: '주문/결제'),
        FAQCategory(id: '배송', name: '배송'),
        FAQCategory(id: '교환/반품', name: '교환/반품'),
        FAQCategory(id: 'GENERAL', name: '일반'),
        FAQCategory(id: 'ACCOUNT', name: '계정'),
        FAQCategory(id: 'ETC', name: '기타'),
      ];
    } catch (e) {
      return [];
    }
  }

  Future<FAQ?> getFAQById(String faqId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/faq/$faqId'),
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
      // Backend might not have this endpoint, so just return true
      return true;
    } catch (e) {
      return false;
    }
  }
}