import 'package:flutter/material.dart';
import '../../../shared/models/payment_models.dart';
import '../../../core/theme/app_theme.dart';

class PaymentMethodSelector extends StatelessWidget {
  final PaymentMethod selectedMethod;
  final Function(PaymentMethod) onMethodSelected;
  final String? hppMethod;
  final Function(String)? onHppMethodChanged;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onMethodSelected,
    this.hppMethod,
    this.onHppMethodChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '결제 수단',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // 결제 수단 목록
            ...PaymentMethod.values.map((method) => _buildPaymentMethodTile(method)),
            
            // 휴대폰 결제 추가 옵션
            if (selectedMethod == PaymentMethod.phone) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              _buildPhonePaymentOptions(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile(PaymentMethod method) {
    final isSelected = selectedMethod == method;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: RadioListTile<PaymentMethod>(
        value: method,
        groupValue: selectedMethod,
        onChanged: (value) {
          if (value != null) {
            onMethodSelected(value);
          }
        },
        selected: isSelected,
        selectedTileColor: AppTheme.primaryColor.withValues(alpha: 0.05),
        title: Row(
          children: [
            // 결제 수단 아이콘 (실제 앱에서는 이미지 사용)
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
              child: _getPaymentMethodIcon(method),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.displayName,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppTheme.primaryColor : Colors.black,
                    ),
                  ),
                  Text(
                    _getPaymentMethodDescription(method),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        controlAffinity: ListTileControlAffinity.trailing,
      ),
    );
  }

  Widget _buildPhonePaymentOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '상품 유형',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                value: '1',
                groupValue: hppMethod,
                onChanged: (value) {
                  if (value != null && onHppMethodChanged != null) {
                    onHppMethodChanged!(value);
                  }
                },
                title: const Text('컨텐츠', style: TextStyle(fontSize: 14)),
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            ),
            Expanded(
              child: RadioListTile<String>(
                value: '2',
                groupValue: hppMethod,
                onChanged: (value) {
                  if (value != null && onHppMethodChanged != null) {
                    onHppMethodChanged!(value);
                  }
                },
                title: const Text('실물상품', style: TextStyle(fontSize: 14)),
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '※ 실물상품: 배송이 필요한 상품 / 컨텐츠: 디지털 상품',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Icon _getPaymentMethodIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.card:
        return Icon(Icons.credit_card, color: AppTheme.primaryColor);
      case PaymentMethod.virtualAccount:
        return const Icon(Icons.account_balance, color: Colors.black87);
      case PaymentMethod.bankTransfer:
        return const Icon(Icons.account_balance_wallet, color: Colors.black54);
      case PaymentMethod.phone:
        return const Icon(Icons.phone_android, color: Colors.black45);
    }
  }

  String _getPaymentMethodDescription(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.card:
        return '신용카드, 체크카드, 간편결제';
      case PaymentMethod.virtualAccount:
        return '가상계좌 발급 후 입금';
      case PaymentMethod.bankTransfer:
        return '실시간 계좌이체';
      case PaymentMethod.phone:
        return '휴대폰 소액결제';
    }
  }
}