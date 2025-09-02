import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/review_model.dart';
import '../services/api_service.dart';

// 상품별 리뷰 목록 Provider
final productReviewsProvider = FutureProvider.family<List<Review>, String>((ref, productId) async {
  final apiService = ref.read(apiServiceProvider);
  try {
    final response = await apiService.get('/api/reviews/product/$productId');
    
    if (response.data['success'] == true) {
      final reviewsData = response.data['data'] as List;
      return reviewsData.map((json) => Review.fromJson(json)).toList();
    } else {
      throw Exception('리뷰 목록을 불러오지 못했습니다: ${response.data['message']}');
    }
  } catch (error) {
    // 에러 발생 시 빈 리스트 반환 (UI에서 자연스럽게 처리)
    return [];
  }
});

// 리뷰 서비스 Provider
final reviewServiceProvider = Provider<ReviewService>((ref) {
  final apiService = ref.read(apiServiceProvider);
  return ReviewService(apiService);
});

class ReviewService {
  final ApiService _apiService;
  
  ReviewService(this._apiService);

  // 상품 리뷰 목록 조회
  Future<List<Review>> getProductReviews(String productId, {
    int page = 1,
    int limit = 20,
    String? sortBy,
  }) async {
    try {
      final response = await _apiService.get(
        '/api/reviews/product/$productId',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (sortBy != null) 'sort': sortBy,
        },
      );

      if (response.data['success'] == true) {
        final reviewsData = response.data['data'] as List;
        return reviewsData.map((json) => Review.fromJson(json)).toList();
      } else {
        throw Exception(response.data['message'] ?? '리뷰 목록을 불러오지 못했습니다');
      }
    } catch (error) {
      throw Exception('리뷰 목록 조회 중 오류가 발생했습니다: $error');
    }
  }

  // 리뷰 작성
  Future<Review> createReview({
    required String productId,
    required int rating,
    required String content,
    List<String>? imageUrls,
  }) async {
    try {
      final response = await _apiService.post('/api/reviews', data: {
        'product_id': productId,
        'rating': rating,
        'content': content,
        if (imageUrls != null && imageUrls.isNotEmpty) 'images': imageUrls,
      });

      if (response.data['success'] == true) {
        return Review.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? '리뷰 작성에 실패했습니다');
      }
    } catch (error) {
      throw Exception('리뷰 작성 중 오류가 발생했습니다: $error');
    }
  }

  // 리뷰 수정
  Future<Review> updateReview({
    required String reviewId,
    int? rating,
    String? content,
    List<String>? imageUrls,
  }) async {
    try {
      final response = await _apiService.put('/api/reviews/$reviewId', data: {
        if (rating != null) 'rating': rating,
        if (content != null) 'content': content,
        if (imageUrls != null) 'images': imageUrls,
      });

      if (response.data['success'] == true) {
        return Review.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? '리뷰 수정에 실패했습니다');
      }
    } catch (error) {
      throw Exception('리뷰 수정 중 오류가 발생했습니다: $error');
    }
  }

  // 리뷰 삭제
  Future<void> deleteReview(String reviewId) async {
    try {
      final response = await _apiService.delete('/api/reviews/$reviewId');

      if (response.data['success'] != true) {
        throw Exception(response.data['message'] ?? '리뷰 삭제에 실패했습니다');
      }
    } catch (error) {
      throw Exception('리뷰 삭제 중 오류가 발생했습니다: $error');
    }
  }

  // 리뷰 도움됨 토글
  Future<void> toggleReviewHelpful(String reviewId) async {
    try {
      final response = await _apiService.post('/api/reviews/$reviewId/helpful');

      if (response.data['success'] != true) {
        throw Exception(response.data['message'] ?? '도움됨 처리에 실패했습니다');
      }
    } catch (error) {
      throw Exception('도움됨 처리 중 오류가 발생했습니다: $error');
    }
  }

  // 리뷰 신고
  Future<void> reportReview({
    required String reviewId,
    required String reason,
    String? description,
  }) async {
    try {
      final response = await _apiService.post('/api/reviews/$reviewId/report', data: {
        'reason': reason,
        if (description != null) 'description': description,
      });

      if (response.data['success'] != true) {
        throw Exception(response.data['message'] ?? '리뷰 신고에 실패했습니다');
      }
    } catch (error) {
      throw Exception('리뷰 신고 중 오류가 발생했습니다: $error');
    }
  }
}