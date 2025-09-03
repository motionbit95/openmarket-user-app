import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class ProductInquirySection extends ConsumerStatefulWidget {
  final String productId;

  const ProductInquirySection({
    super.key,
    required this.productId,
  });

  @override
  ConsumerState<ProductInquirySection> createState() => _ProductInquirySectionState();
}

class _ProductInquirySectionState extends ConsumerState<ProductInquirySection> {
  bool _isExpanded = false;

  // 샘플 문의 데이터 (추후 API 연동)
  final List<ProductInquiry> _inquiries = [
    ProductInquiry(
      id: '1',
      question: '배송은 언제쯤 가능한가요?',
      questioner: '구매***',
      questionDate: DateTime.now().subtract(const Duration(days: 2)),
      answer: '주문 확정 후 2-3일 내 배송 시작됩니다. 택배 배송으로 진행되며, 배송 완료까지는 보통 3-5일 정도 소요됩니다.',
      answerer: '판매자',
      answerDate: DateTime.now().subtract(const Duration(days: 1)),
      isPrivate: false,
    ),
    ProductInquiry(
      id: '2',
      question: '사이즈 교환이 가능한가요?',
      questioner: '김**',
      questionDate: DateTime.now().subtract(const Duration(days: 5)),
      answer: '네, 구매 후 7일 이내 미착용 상태로 사이즈 교환 가능합니다. 단, 왕복 배송비는 고객 부담입니다.',
      answerer: '판매자',
      answerDate: DateTime.now().subtract(const Duration(days: 4)),
      isPrivate: false,
    ),
    ProductInquiry(
      id: '3',
      question: '개인정보 관련 문의입니다',
      questioner: '이**',
      questionDate: DateTime.now().subtract(const Duration(days: 7)),
      isPrivate: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.dividerColor,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowColor.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 섹션 헤더
          _buildSectionHeader(),
          
          if (_isExpanded) ...[
            const Divider(height: 1, color: AppTheme.dividerColor),
            
            // 문의 작성 버튼
            _buildInquiryWriteButton(),
            
            // 문의 목록
            if (_inquiries.isNotEmpty) ...[
              const Divider(height: 1, color: AppTheme.dividerColor),
              _buildInquiryList(),
            ] else
              _buildEmptyState(),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '상품 문의',
                    style: AppTheme.headlineSmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  '궁금한 점을 판매자에게 직접 물어보세요',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              if (_inquiries.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_inquiries.length}개',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _isExpanded 
                        ? Icons.keyboard_arrow_up 
                        : Icons.keyboard_arrow_down,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInquiryWriteButton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => _showInquiryDialog(),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('문의하기'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: BorderSide(color: AppTheme.primaryColor, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInquiryList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _inquiries.length,
      separatorBuilder: (context, index) => const Divider(
        height: 1,
        color: AppTheme.dividerColor,
      ),
      itemBuilder: (context, index) {
        final inquiry = _inquiries[index];
        return _buildInquiryItem(inquiry);
      },
    );
  }

  Widget _buildInquiryItem(ProductInquiry inquiry) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 질문
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Q',
                  style: AppTheme.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (inquiry.isPrivate)
                      Row(
                        children: [
                          Icon(
                            Icons.lock_outlined,
                            size: 14,
                            color: AppTheme.textTertiary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '비공개 문의',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.textTertiary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        inquiry.question,
                        style: AppTheme.bodyMedium.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          inquiry.questioner,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${inquiry.questionDate.month}/${inquiry.questionDate.day}',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          // 답변 (있는 경우)
          if (inquiry.answer != null && !inquiry.isPrivate) ...[
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'A',
                    style: AppTheme.bodySmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        inquiry.answer!,
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            inquiry.answerer!,
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${inquiry.answerDate!.month}/${inquiry.answerDate!.day}',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.textLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.help_outline,
              size: 48,
              color: AppTheme.textLight,
            ),
            const SizedBox(height: 16),
            Text(
              '아직 문의가 없습니다',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '궁금한 점을 판매자에게 문의해보세요',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInquiryDialog() {
    showDialog(
      context: context,
      builder: (context) => const InquiryWriteDialog(),
    );
  }
}

// 문의 작성 다이얼로그
class InquiryWriteDialog extends StatefulWidget {
  const InquiryWriteDialog({super.key});

  @override
  State<InquiryWriteDialog> createState() => _InquiryWriteDialogState();
}

class _InquiryWriteDialogState extends State<InquiryWriteDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _isPrivate = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '상품 문의',
              style: AppTheme.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '판매자에게 궁금한 점을 문의해주세요',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            
            // 문의 내용 입력
            TextField(
              controller: _controller,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: '문의 내용을 입력해주세요',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppTheme.borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // 비공개 문의 체크박스
            Row(
              children: [
                Checkbox(
                  value: _isPrivate,
                  onChanged: (value) {
                    setState(() {
                      _isPrivate = value ?? false;
                    });
                  },
                  activeColor: AppTheme.primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  '비공개 문의',
                  style: AppTheme.bodyMedium,
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.lock_outlined,
                  size: 16,
                  color: AppTheme.textTertiary,
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // 버튼들
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => context.pop(),
                    child: Text(
                      '취소',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _controller.text.trim().isNotEmpty
                        ? () {
                            // TODO: 문의 등록 API 호출
                            context.pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('문의가 등록되었습니다')),
                            );
                          }
                        : null,
                    child: const Text('등록'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 문의 모델
class ProductInquiry {
  final String id;
  final String question;
  final String questioner;
  final DateTime questionDate;
  final String? answer;
  final String? answerer;
  final DateTime? answerDate;
  final bool isPrivate;

  ProductInquiry({
    required this.id,
    required this.question,
    required this.questioner,
    required this.questionDate,
    this.answer,
    this.answerer,
    this.answerDate,
    this.isPrivate = false,
  });
}