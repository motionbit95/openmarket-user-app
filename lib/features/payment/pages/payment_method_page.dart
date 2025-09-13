import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../../../shared/providers/payment_provider.dart';
import '../../../shared/models/payment_models.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/order_summary_card.dart';
import '../widgets/payment_method_selector.dart';
import 'payment_process_page.dart';

class PaymentMethodPage extends StatefulWidget {
  const PaymentMethodPage({super.key});

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('결제수단 선택', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Consumer<PaymentProvider>(
        builder: (context, paymentProvider, child) {
          if (paymentProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (paymentProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(paymentProvider.error!),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('이전 단계로'),
                  ),
                ],
              ),
            );
          }

          final order = paymentProvider.currentOrder;
          if (order == null) {
            return const Center(
              child: Text('주문 정보를 찾을 수 없습니다.'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 주문 요약
                OrderSummaryCard(
                  order: order,
                  paymentAmounts: paymentProvider.paymentAmounts,
                  selectedCoupon: paymentProvider.selectedCoupon,
                ),
                
                const SizedBox(height: 16),
                
                // 결제 수단 선택
                PaymentMethodSelector(
                  selectedMethod: paymentProvider.selectedPaymentMethod,
                  onMethodSelected: paymentProvider.selectPaymentMethod,
                  hppMethod: paymentProvider.hppMethod,
                  onHppMethodChanged: paymentProvider.setHppMethod,
                ),
                
                const SizedBox(height: 24),
                
                // 최종 결제 금액
                _buildFinalAmount(paymentProvider.paymentAmounts),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Consumer<PaymentProvider>(
        builder: (context, paymentProvider, child) {
          final finalAmount = paymentProvider.paymentAmounts['finalAmount'] ?? 0;
          
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.3),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '총 결제금액',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${_formatCurrency(finalAmount.toInt())}원',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: paymentProvider.isLoading ? null : _processPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: paymentProvider.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : Text(
                          '${_formatCurrency(finalAmount.toInt())}원 결제하기',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFinalAmount(Map<String, double> amounts) {
    return Card(
      color: AppTheme.primaryColor.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '최종 결제금액',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${_formatCurrency((amounts['finalAmount'] ?? 0).toInt())}원',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processPayment() async {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);

    // 결제 요청 전 validation
    if (!_validatePaymentMethod(paymentProvider)) {
      return;
    }

    try {
      // returnUrl 생성 (웹 환경에서는 현재 페이지 URL 또는 가상 URL 사용)
      String returnUrl;
      if (kIsWeb) {
        // 웹 환경에서는 현재 페이지의 호스트를 사용하거나 about:blank 사용
        returnUrl = 'about:blank';
      } else {
        // 모바일 앱에서는 deep link 사용
        returnUrl = '${Uri.base.scheme}://${Uri.base.host}/payment/callback';
      }

      final success = await paymentProvider.requestPayment(returnUrl);
      
      if (success && paymentProvider.paymentResponse != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentProcessPage(
              paymentResponse: paymentProvider.paymentResponse!,
            ),
          ),
        );
      } else if (paymentProvider.error != null) {
        _showErrorDialog(paymentProvider.error!);
      }
    } catch (e) {
      _showErrorDialog('결제 요청 중 오류가 발생했습니다: $e');
    }
  }

  bool _validatePaymentMethod(PaymentProvider paymentProvider) {
    final method = paymentProvider.selectedPaymentMethod;

    switch (method) {
      case PaymentMethod.virtualAccount:
        if (paymentProvider.notiUrl == null || paymentProvider.notiUrl!.isEmpty) {
          _showErrorDialog('가상계좌 결제를 위한 입금통보 URL이 설정되지 않았습니다.');
          return false;
        }
        break;
      case PaymentMethod.phone:
        if (paymentProvider.hppMethod == null || paymentProvider.hppMethod!.isEmpty) {
          _showErrorDialog('휴대폰 결제를 위한 상품유형이 설정되지 않았습니다.');
          return false;
        }
        break;
      default:
        break;
    }

    return true;
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('오류'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}