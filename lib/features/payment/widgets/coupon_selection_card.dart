import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class CouponSelectionCard extends StatelessWidget {
  final List<Map<String, dynamic>> availableCoupons;
  final Map<String, dynamic>? selectedCoupon;
  final Function(Map<String, dynamic>?) onCouponSelected;

  const CouponSelectionCard({
    super.key,
    required this.availableCoupons,
    required this.selectedCoupon,
    required this.onCouponSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '쿠폰',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: availableCoupons.isNotEmpty
                    ? () => _showCouponSelection(context)
                    : null,
                  child: Text(availableCoupons.isNotEmpty ? '선택' : ''),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (selectedCoupon != null) ...[
              _buildCouponInfo(selectedCoupon!),
            ] else if (availableCoupons.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '사용 가능한 쿠폰 ${availableCoupons.length}장',
                  style: TextStyle(color: AppTheme.primaryColor),
                  textAlign: TextAlign.center,
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '사용 가능한 쿠폰이 없습니다',
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCouponInfo(Map<String, dynamic> coupon) {
    final discountMode = coupon['discount_mode'];
    final discountAmount = coupon['discount_amount'];
    final title = coupon['title'] ?? '';
    final content = coupon['content'] ?? '';

    String discountText;
    if (discountMode == 'amount') {
      discountText = '${_formatCurrency(discountAmount)}원 할인';
    } else {
      discountText = '$discountAmount% 할인';
      if (coupon['discount_max'] != null) {
        discountText += ' (최대 ${_formatCurrency(coupon['discount_max'])}원)';
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => onCouponSelected(null),
                child: const Icon(
                  Icons.close,
                  size: 20,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            discountText,
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              content,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
          if (coupon['min_order_amount'] != null && coupon['min_order_amount'] > 0) ...[
            const SizedBox(height: 4),
            Text(
              '${_formatCurrency(coupon['min_order_amount'])}원 이상 구매시',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showCouponSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Text(
                  '쿠폰 선택',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    itemCount: availableCoupons.length + 1,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return ListTile(
                          selected: selectedCoupon == null,
                          selectedTileColor: Colors.grey.withOpacity(0.1),
                          leading: Radio<int>(
                            value: -1,
                            groupValue: selectedCoupon != null 
                              ? availableCoupons.indexWhere((c) => c['id'] == selectedCoupon!['id'])
                              : -1,
                            onChanged: (_) {
                              onCouponSelected(null);
                              Navigator.pop(context);
                            },
                          ),
                          title: const Text('쿠폰 사용 안함'),
                          onTap: () {
                            onCouponSelected(null);
                            Navigator.pop(context);
                          },
                        );
                      }

                      final couponIndex = index - 1;
                      final coupon = availableCoupons[couponIndex];
                      final isSelected = selectedCoupon?['id'] == coupon['id'];

                      return Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          selected: isSelected,
                          selectedTileColor: AppTheme.primaryColor.withOpacity(0.05),
                          leading: Radio<int>(
                            value: couponIndex,
                            groupValue: selectedCoupon != null 
                              ? availableCoupons.indexWhere((c) => c['id'] == selectedCoupon!['id'])
                              : -1,
                            onChanged: (_) {
                              onCouponSelected(coupon);
                              Navigator.pop(context);
                            },
                          ),
                          title: _buildCouponListItem(coupon),
                          onTap: () {
                            onCouponSelected(coupon);
                            Navigator.pop(context);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCouponListItem(Map<String, dynamic> coupon) {
    final discountMode = coupon['discount_mode'];
    final discountAmount = coupon['discount_amount'];
    final title = coupon['title'] ?? '';
    final content = coupon['content'] ?? '';

    String discountText;
    if (discountMode == 'amount') {
      discountText = '${_formatCurrency(discountAmount)}원 할인';
    } else {
      discountText = '$discountAmount% 할인';
      if (coupon['discount_max'] != null) {
        discountText += ' (최대 ${_formatCurrency(coupon['discount_max'])}원)';
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          discountText,
          style: TextStyle(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        if (content.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            content,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
        if (coupon['min_order_amount'] != null && coupon['min_order_amount'] > 0) ...[
          const SizedBox(height: 4),
          Text(
            '${_formatCurrency(coupon['min_order_amount'])}원 이상 구매시',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
        if (coupon['valid_to'] != null) ...[
          const SizedBox(height: 4),
          Text(
            '유효기간: ${_formatDate(coupon['valid_to'])}까지',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[500],
            ),
          ),
        ],
      ],
    );
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0';
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }
}