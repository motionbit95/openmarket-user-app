import 'package:json_annotation/json_annotation.dart';

part 'review_model.g.dart';

@JsonSerializable()
class Review {
  final String id;
  
  @JsonKey(name: 'product_id')
  final String productId;
  
  @JsonKey(name: 'user_id')
  final String userId;
  
  @JsonKey(name: 'user_name')
  final String userName;
  
  final int rating;
  final String content;
  
  final List<String>? images;
  
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  const Review({
    required this.id,
    required this.productId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.content,
    this.images,
    required this.createdAt,
    this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewToJson(this);

  // 날짜 포맷
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return '방금 전';
        }
        return '${difference.inMinutes}분 전';
      }
      return '${difference.inHours}시간 전';
    } else if (difference.inDays < 30) {
      return '${difference.inDays}일 전';
    } else {
      return '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')}';
    }
  }

  // 평점 문자열
  String get ratingText {
    switch (rating) {
      case 5:
        return '매우 만족';
      case 4:
        return '만족';
      case 3:
        return '보통';
      case 2:
        return '불만족';
      case 1:
        return '매우 불만족';
      default:
        return '평가 없음';
    }
  }

  // 리뷰에 이미지가 있는지 확인
  bool get hasImages => images != null && images!.isNotEmpty;

  // 리뷰 내용 요약 (긴 텍스트의 경우)
  String getContentSummary({int maxLength = 100}) {
    if (content.length <= maxLength) {
      return content;
    }
    return '${content.substring(0, maxLength)}...';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Review &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Review{id: $id, productId: $productId, userName: $userName, rating: $rating, content: $content}';
  }
}