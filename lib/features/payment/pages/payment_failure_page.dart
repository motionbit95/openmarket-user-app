import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../shared/models/payment_models.dart';
import '../../../shared/providers/payment_provider.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/theme/app_theme.dart';
import 'payment_method_page.dart';

class PaymentFailurePage extends StatelessWidget {
  final String errorMessage;
  final Order? order;
  final String? failureReason;

  const PaymentFailurePage({
    super.key,
    required this.errorMessage,
    this.order,
    this.failureReason,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _navigateToHome(context);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 실패 아이콘
                      Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 60,
                          color: Colors.white,
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // 실패 메시지
                      const Text(
                        '결제에 실패했습니다',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      Text(
                        _getDetailedErrorMessage(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                          height: 1.5,
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // 오류 상세 정보 카드
                      _buildErrorInfoCard(),
                      
                      const SizedBox(height: 24),
                      
                      // 주문 정보 카드 (주문이 있는 경우)
                      if (order != null) ...[ 
                        _buildOrderInfoCard(),
                        const SizedBox(height: 24),
                      ],
                      
                      // 해결방법 안내
                      _buildSolutionGuide(),
                    ],
                  ),
                ),
                
                // 하단 버튼들
                _buildBottomButtons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorInfoCard() {
    return Card(
      elevation: 2,
      color: Colors.red.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: Colors.red[700],
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  '오류 정보',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildInfoRow('오류 메시지', errorMessage, canCopy: true),
            
            if (failureReason != null && failureReason!.isNotEmpty) ...[ 
              const SizedBox(height: 12),
              _buildInfoRow('실패 사유', failureReason!, canCopy: true),
            ],
            
            const SizedBox(height: 12),
            _buildInfoRow('발생 시각', _formatDateTime(DateTime.now())),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderInfoCard() {
    if (order == null) return const SizedBox.shrink();
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '주문 정보',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildInfoRow('주문번호', order!.orderNumber),
            const SizedBox(height: 12),
            _buildInfoRow('결제금액', '${_formatCurrency(order!.finalAmount.toInt())}원'),
            const SizedBox(height: 12),
            _buildInfoRow('주문상품', '${order!.orderItems.first.productName}${order!.orderItems.length > 1 ? ' 외 ${order!.orderItems.length - 1}건' : ''}'),
          ],
        ),
      ),
    );
  }

  Widget _buildSolutionGuide() {
    return Card(
      elevation: 2,
      color: Colors.blue.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: Colors.blue[700],
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  '해결 방법',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ..._getSolutionSteps().map((step) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 6, right: 12),
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      step,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool canCopy = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (canCopy) ...[ 
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _copyToClipboard(value),
                  child: Icon(
                    Icons.copy,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Column(
      children: [
        // 다시 결제하기 버튼 (주문이 있는 경우)
        if (order != null) ...[ 
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _retryPayment(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                '다시 결제하기',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        
        // 홈으로 가기 버튼
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => _navigateToHome(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: const BorderSide(color: AppTheme.primaryColor),
            ),
            child: const Text(
              '홈으로 가기',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // 고객센터 문의 버튼
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => _contactCustomerService(context),
            child: Text(
              '고객센터 문의',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _retryPayment(BuildContext context) {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    
    if (order != null) {
      paymentProvider.setCurrentOrder(order!);
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const PaymentMethodPage(),
        ),
      );
    }
  }

  void _navigateToHome(BuildContext context) {
    // GoRouter를 사용한 홈 이동
    context.go(AppRoutes.home);
  }

  void _contactCustomerService(BuildContext context) async {
    // 고객센터 연결 옵션을 보여주는 다이얼로그 표시
    await showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('고객센터 문의'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('어떤 방식으로 문의하시겠습니까?'),
            const SizedBox(height: 16),
            
            // 전화 문의 버튼
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _makePhoneCall(context),
                icon: const Icon(Icons.phone),
                label: const Text('전화 문의\n1588-1234'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // 이메일 문의 버튼
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _sendEmail(context),
                icon: const Icon(Icons.email),
                label: const Text('이메일 문의\nsupport@openmarket.com'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
        ],
      ),
    );
  }

  // 전화 걸기
  void _makePhoneCall(BuildContext context) async {
    const phoneNumber = 'tel:1588-1234';
    try {
      if (kIsWeb) {
        // 웹에서는 전화번호를 클립보드에 복사
        await Clipboard.setData(const ClipboardData(text: '1588-1234'));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('전화번호가 클립보드에 복사되었습니다: 1588-1234'),
              backgroundColor: AppTheme.primaryColor,
            ),
          );
          Navigator.of(context).pop(); // 다이얼로그 닫기
        }
      } else {
        // 모바일에서는 직접 전화 앱 실행
        final Uri phoneUri = Uri.parse(phoneNumber);
        if (await canLaunchUrl(phoneUri)) {
          await launchUrl(phoneUri);
        } else {
          throw 'Could not launch $phoneNumber';
        }
        if (context.mounted) {
          Navigator.of(context).pop(); // 다이얼로그 닫기
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('전화 연결에 실패했습니다. 1588-1234로 직접 연락해주세요.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // 이메일 전송
  void _sendEmail(BuildContext context) async {
    final String subject = '결제 실패 문의 - 주문번호: ${order?.orderNumber ?? 'N/A'}';
    final String body = '''
안녕하세요. 결제 실패 관련 문의드립니다.

■ 오류 내용
$errorMessage

■ 주문 정보
- 주문번호: ${order?.orderNumber ?? 'N/A'}
- 주문 금액: ${order?.finalAmount ?? 'N/A'}원
- 결제 시도 시간: ${DateTime.now().toString()}

■ 추가 사항
$failureReason

빠른 처리 부탁드립니다.
    ''';

    final String emailUrl = 'mailto:support@openmarket.com'
        '?subject=${Uri.encodeComponent(subject)}'
        '&body=${Uri.encodeComponent(body)}';

    try {
      final Uri emailUri = Uri.parse(emailUrl);
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
        if (context.mounted) {
          Navigator.of(context).pop(); // 다이얼로그 닫기
        }
      } else {
        throw 'Could not launch email';
      }
    } catch (e) {
      if (context.mounted) {
        // 이메일 앱이 없는 경우 클립보드에 복사
        await Clipboard.setData(ClipboardData(text: 'support@openmarket.com'));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('이메일 주소가 클립보드에 복사되었습니다: support@openmarket.com'),
            backgroundColor: AppTheme.primaryColor,
          ),
        );
        Navigator.of(context).pop(); // 다이얼로그 닫기
      }
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
  }

  String _getDetailedErrorMessage() {
    if (failureReason != null && failureReason!.isNotEmpty) {
      return '$errorMessage\n\n$failureReason';
    }
    
    if (errorMessage.contains('승인거절')) {
      return '$errorMessage\n\n카드 승인이 거절되었습니다.\n다른 카드로 시도하거나 카드사에 문의해주세요.';
    } else if (errorMessage.contains('한도초과')) {
      return '$errorMessage\n\n카드 한도가 초과되었습니다.\n카드 한도를 확인하시거나 다른 결제 수단을 이용해주세요.';
    } else if (errorMessage.contains('네트워크')) {
      return '$errorMessage\n\n네트워크 오류가 발생했습니다.\n잠시 후 다시 시도해주세요.';
    }
    
    return '$errorMessage\n\n문제가 지속될 경우 고객센터로 문의해주세요.';
  }

  List<String> _getSolutionSteps() {
    if (errorMessage.contains('승인거절')) {
      return [
        '다른 결제 카드로 시도해보세요',
        '카드 한도 및 잔액을 확인해주세요',
        '카드사에 해외결제 차단 여부를 문의해주세요',
        '문제가 지속되면 카드사에 직접 문의해주세요',
      ];
    } else if (errorMessage.contains('한도초과')) {
      return [
        '카드 이용한도를 확인해주세요',
        '다른 결제 카드를 사용해보세요',
        '카드사 앱/웹사이트에서 한도를 조정해보세요',
        '계좌이체나 가상계좌 결제를 이용해보세요',
      ];
    } else if (errorMessage.contains('네트워크')) {
      return [
        '인터넷 연결 상태를 확인해주세요',
        '잠시 후 다시 시도해주세요',
        'WiFi와 모바일 데이터를 번갈아 시도해보세요',
        '앱을 재시작한 후 다시 시도해주세요',
      ];
    }
    
    return [
      '결제 정보를 다시 확인해주세요',
      '다른 결제 수단을 시도해보세요',
      '잠시 후 다시 시도해주세요',
      '문제가 지속되면 고객센터로 문의해주세요',
    ];
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}년 ${dateTime.month}월 ${dateTime.day}일 '
           '${dateTime.hour.toString().padLeft(2, '0')}:'
           '${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}