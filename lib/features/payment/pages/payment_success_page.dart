import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../shared/models/payment_models.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../profile/pages/order_detail_page.dart';

class PaymentSuccessPage extends StatelessWidget {
  final Order order;
  final PaymentInfo? paymentInfo;

  const PaymentSuccessPage({
    super.key,
    required this.order,
    this.paymentInfo,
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
                      // 성공 아이콘
                      Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 60,
                          color: Colors.white,
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // 성공 메시지
                      const Text(
                        '결제가 완료되었습니다!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      Text(
                        '주문이 정상적으로 처리되었습니다.\n주문 상세에서 배송 상태를 확인하실 수 있습니다.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                          height: 1.5,
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // 주문 정보 카드
                      _buildOrderInfoCard(),
                      
                      const SizedBox(height: 24),
                      
                      // 결제 정보 카드 (결제 정보가 있는 경우)
                      if (paymentInfo != null) ...[ 
                        _buildPaymentInfoCard(),
                        const SizedBox(height: 24),
                      ],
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

  Widget _buildOrderInfoCard() {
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
            
            _buildInfoRow('주문번호', order.orderNumber, canCopy: true),
            const SizedBox(height: 12),
            _buildInfoRow('주문일시', _formatDateTime(order.createdAt)),
            const SizedBox(height: 12),
            _buildInfoRow('결제금액', '${_formatCurrency(order.finalAmount.toInt())}원'),
            const SizedBox(height: 12),
            _buildInfoRow('주문상품', '${order.orderItems.first.productName}${order.orderItems.length > 1 ? ' 외 ${order.orderItems.length - 1}건' : ''}'),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfoCard() {
    if (paymentInfo == null) return const SizedBox.shrink();
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '결제 정보',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildInfoRow('결제수단', paymentInfo!.paymentMethod ?? ''),
            const SizedBox(height: 12),
            
            if (paymentInfo!.cardInfo != null) ...[ 
              _buildInfoRow('카드정보', paymentInfo!.cardInfo!),
              const SizedBox(height: 12),
            ],
            
            if (paymentInfo!.virtualAccountInfo != null) ...[ 
              _buildInfoRow('가상계좌', paymentInfo!.virtualAccountInfo!),
              const SizedBox(height: 12),
            ],
            
            _buildInfoRow('승인번호', paymentInfo!.transactionId ?? ''),
            const SizedBox(height: 12),
            _buildInfoRow('결제완료시각', _formatDateTime(paymentInfo!.paidAt ?? DateTime.now())),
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
        // 주문 상세 보기 버튼
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _navigateToOrderDetail(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              '주문 상세 보기',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // 쇼핑 계속하기 버튼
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
              '쇼핑 계속하기',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _navigateToOrderDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailPage(orderId: order.id),
      ),
    );
  }

  void _navigateToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
      (route) => false,
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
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