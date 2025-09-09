import 'package:flutter/material.dart';
import '../../../shared/models/payment_models.dart';

class OrderSummaryCard extends StatelessWidget {
  final Order order;
  final Map<String, double>? paymentAmounts;
  final Map<String, dynamic>? selectedCoupon;

  const OrderSummaryCard({
    super.key,
    required this.order,
    this.paymentAmounts,
    this.selectedCoupon,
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
              '주문 상품',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            
            // 주문 상품 목록
            ...order.orderItems.map((item) => _buildOrderItem(item)),
            
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            
            // 금액 정보
            _buildAmountInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItem(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 상품 이미지 (임시)
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.image, color: Colors.grey),
          ),
          const SizedBox(width: 12),
          
          // 상품 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.skuDisplayName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.skuDisplayName!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_formatCurrency(item.unitPrice.toInt())}원 × ${item.quantity}개',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      '${_formatCurrency(item.totalPrice.toInt())}원',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountInfo() {
    final amounts = paymentAmounts ?? {
      'totalAmount': order.totalAmount,
      'discountAmount': order.discountAmount,
      'deliveryFee': order.deliveryFee,
      'finalAmount': order.finalAmount,
    };

    return Column(
      children: [
        _buildAmountRow('상품금액', amounts['totalAmount'] ?? 0),
        
        if ((amounts['discountAmount'] ?? 0) > 0)
          _buildAmountRow('할인금액', -(amounts['discountAmount'] ?? 0), isDiscount: true),
        
        _buildAmountRow('배송비', amounts['deliveryFee'] ?? 0),
        
        const SizedBox(height: 8),
        const Divider(),
        const SizedBox(height: 8),
        
        _buildAmountRow(
          '총 결제금액', 
          amounts['finalAmount'] ?? 0, 
          isTotal: true,
        ),
      ],
    );
  }

  Widget _buildAmountRow(String label, double amount, {bool isDiscount = false, bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '${isDiscount && amount < 0 ? '' : amount < 0 ? '-' : ''}${_formatCurrency(amount.abs().toInt())}원',
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal 
                ? Colors.blue 
                : isDiscount 
                  ? Colors.red 
                  : Colors.black,
            ),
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