import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/terms_model.dart';

class TermsService {
  static const String _baseUrl = ApiConstants.baseUrl;

  Future<List<Terms>> getAllTerms() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/terms'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Terms.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load terms: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Terms> getLatestTermsByType(String type) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/terms/latest/$type'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Terms.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        throw Exception('Terms not found for type: $type');
      } else {
        throw Exception('Failed to load terms: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Terms> getTermsById(String termsId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/terms/$termsId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Terms.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        throw Exception('Terms not found');
      } else {
        throw Exception('Failed to load terms: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 주요 약관들을 한번에 가져오는 편의 메서드
  Future<Map<String, Terms>> getEssentialTerms() async {
    try {
      final Map<String, Terms> terms = {};
      
      // 필수 약관들 병렬로 가져오기
      final futures = [
        getLatestTermsByType('service'),
        getLatestTermsByType('privacy'),
      ];

      final results = await Future.wait(futures, eagerError: false);
      
      if (results[0] != null) terms['service'] = results[0] as Terms;
      if (results[1] != null) terms['privacy'] = results[1] as Terms;
      
      // 선택 약관들도 가져오기 시도 (실패해도 괜찮음)
      try {
        terms['marketing'] = await getLatestTermsByType('marketing');
      } catch (e) {
        // 마케팅 약관이 없을 수 있음
      }
      
      try {
        terms['location'] = await getLatestTermsByType('location');
      } catch (e) {
        // 위치기반 약관이 없을 수 있음
      }

      return terms;
    } catch (e) {
      throw Exception('Failed to load essential terms: $e');
    }
  }
}