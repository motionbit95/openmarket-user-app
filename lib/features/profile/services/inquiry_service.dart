import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inquiry_model.dart';
import '../../../shared/services/api_service.dart';
import '../../../core/constants/api_constants.dart';

// Provider for InquiryService
final inquiryServiceProvider = Provider<InquiryService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return InquiryService(apiService);
});

class InquiryService {
  final ApiService _apiService;

  InquiryService(this._apiService);

  Future<List<Inquiry>> getUserInquiries(
    String userId, {
    InquiryStatus? status,
    InquiryCategory? category,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      if (status != null) {
        queryParams['status'] = status.value;
      }
      
      if (category != null) {
        queryParams['category'] = category.value;
      }
      
      final response = await _apiService.get(
        '${ApiConstants.inquiry}/user/$userId',
        queryParameters: queryParams,
      );
      
      if (response.data['inquiries'] != null) {
        return (response.data['inquiries'] as List)
            .map((json) => Inquiry.fromJson(json))
            .toList();
      }
      
      return [];
    } catch (e) {
      // API 오류 시 더미 데이터로 폴백
      return _getDummyInquiries();
    }
  }

  List<Inquiry> _getDummyInquiries() {
    final now = DateTime.now();

    return [
      Inquiry(
        id: 'inquiry1',
        userId: 'user1',
        title: '배송 일정 문의',
        content: '주문한 상품의 배송 일정이 궁금합니다. 언제쯤 도착할 예정인가요?',
        category: InquiryCategory.order,
        status: InquiryStatus.completed,
        isSecret: false,
        attachments: [],
        replies: [
          InquiryReply(
            id: 'reply1',
            inquiryId: 'inquiry1',
            content: '안녕하세요. 주문하신 상품은 내일 배송 예정입니다. 감사합니다.',
            adminId: 'admin1',
            adminName: '고객센터',
            createdAt: DateTime.now().subtract(const Duration(days: 2)),
          ),
        ],
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Inquiry(
        id: 'inquiry2',
        userId: 'user1',
        title: '결제 관련 문의',
        content: '결제 후 주문 상태가 변경되지 않는 것 같습니다. 확인 부탁드립니다.',
        category: InquiryCategory.payment,
        status: InquiryStatus.processing,
        isSecret: true,
        attachments: [],
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Inquiry(
        id: 'inquiry3',
        userId: 'user1',
        title: '상품 교환 문의',
        content: '받은 상품에 작은 스크래치가 있어서 교환하고 싶습니다.',
        category: InquiryCategory.product,
        status: InquiryStatus.pending,
        isSecret: false,
        attachments: ['image1.jpg'],
        createdAt: now.subtract(const Duration(hours: 12)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
    ];
  }

  Future<Inquiry?> getInquiryById(String inquiryId) async {
    try {
      final inquiries = _getDummyInquiries();
      return inquiries.firstWhere(
        (inquiry) => inquiry.id == inquiryId,
        orElse: () => throw Exception('Inquiry not found'),
      );
    } catch (e) {
      return null;
    }
  }

  Future<Inquiry> createInquiry(CreateInquiryRequest request) async {
    try {
      // 로컬에서는 새로운 문의를 생성하여 반환
      final newInquiry = Inquiry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: request.userId,
        title: request.title,
        content: request.content,
        category: request.category,
        status: InquiryStatus.pending,
        isSecret: request.isSecret ?? false,
        attachments: request.attachments ?? [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // 실제 앱에서는 SharedPreferences에 저장해야 함
      await Future.delayed(const Duration(milliseconds: 500));
      return newInquiry;
    } catch (e) {
      throw Exception('문의 등록에 실패했습니다: $e');
    }
  }

  Future<bool> deleteInquiry(String inquiryId) async {
    try {
      // 로컬 구현에서는 항상 성공으로 처리
      await Future.delayed(const Duration(milliseconds: 300));
      return true;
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

  Future<List<InquiryAttachment>> getInquiryAttachments(
    String inquiryId,
  ) async {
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
