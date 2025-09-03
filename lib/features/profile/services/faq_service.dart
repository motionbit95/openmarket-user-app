import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/faq_model.dart';

class FaqService {
  static const String _baseUrl = ApiConstants.baseUrl;

  Future<List<Faq>> getAllFaqs() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/faq'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Faq.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load FAQs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<Faq>> getUserFaqs() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/faq/user'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Faq.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load user FAQs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Faq> getFaqById(String faqId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/faq/$faqId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Faq.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        throw Exception('FAQ not found');
      } else {
        throw Exception('Failed to load FAQ: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // FAQ를 타입별로 그룹화하는 편의 메서드
  Map<FaqType, List<Faq>> groupFaqsByType(List<Faq> faqs) {
    final Map<FaqType, List<Faq>> grouped = {};
    
    for (final faq in faqs) {
      final type = faq.faqType;
      if (!grouped.containsKey(type)) {
        grouped[type] = [];
      }
      grouped[type]!.add(faq);
    }
    
    return grouped;
  }

  // 검색 기능
  List<Faq> searchFaqs(List<Faq> faqs, String query) {
    if (query.isEmpty) return faqs;
    
    final lowerQuery = query.toLowerCase();
    return faqs.where((faq) =>
      faq.title.toLowerCase().contains(lowerQuery) ||
      faq.content.toLowerCase().contains(lowerQuery)
    ).toList();
  }
}