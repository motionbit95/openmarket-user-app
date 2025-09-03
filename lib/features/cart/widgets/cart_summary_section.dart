import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/cart_item_model.dart';

class CartSummarySection extends StatelessWidget {
  final CartSummary summary;
  final VoidCallback? onOrderPressed;

  const CartSummarySection({
    super.key,
    required this.summary,
    this.onOrderPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 요약 정보 토글 버튼
              _buildSummaryToggle(context),
              
              const SizedBox(height: 16),
              
              // 주요 정보 (항상 표시)
              _buildMainSummary(context),
              
              const SizedBox(height: 16),
              
              // 주문하기 버튼
              _buildOrderButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryToggle(BuildContext context) {
    return ExpansionTile(
      title: Text(
        '주문 요약',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        '${summary.totalItems}개 상품',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppTheme.textSecondary,
        ),
      ),
      trailing: Icon(
        Icons.keyboard_arrow_down,
        color: AppTheme.textSecondary,
      ),
      initiallyExpanded: false,
      children: [
        _buildDetailedSummary(context),
      ],
    );
  }

  Widget _buildMainSummary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '총 결제금액',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (summary.totalDiscount > 0) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '할인: -${summary.formattedTotalDiscount}',
                      style: TextStyle(
                        color: AppTheme.saleColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (summary.shippingFee == 0) ...[
                      const SizedBox(width: 8),
                      Text(
                        '무료배송',
                        style: TextStyle(
                          color: AppTheme.successColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
          Text(
            summary.formattedFinalTotal,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedSummary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildSummaryRow(
            context,
            '상품금액',
            summary.formattedSubtotal,
          ),
          
          if (summary.totalDiscount > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow(
              context,
              '할인금액',
              '-${summary.formattedTotalDiscount}',
              valueColor: AppTheme.saleColor,
            ),
          ],
          
          const SizedBox(height: 8),
          _buildSummaryRow(
            context,
            '배송비',
            summary.formattedShippingFee,
            valueColor: summary.shippingFee == 0 
                ? AppTheme.successColor 
                : null,
          ),
          
          if (summary.shippingFee == 0 && summary.subtotal >= 50000) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.check_circle,
                  size: 14,
                  color: AppTheme.successColor,
                ),
                const SizedBox(width: 4),
                Text(
                  '50,000원 이상 무료배송 혜택',
                  style: TextStyle(
                    color: AppTheme.successColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
          
          const SizedBox(height: 12),
          Container(
            height: 1,
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 12),
          
          _buildSummaryRow(
            context,
            '총 결제금액',
            summary.formattedFinalTotal,
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal 
                ? Theme.of(context).colorScheme.onSurface
                : AppTheme.textSecondary,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? (isTotal 
                ? Theme.of(context).primaryColor
                : Theme.of(context).colorScheme.onSurface),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderButton(BuildContext context) {
    final isEnabled = onOrderPressed != null && 
                     summary.totalItems > 0 && 
                     !summary.hasUnavailableItems;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isEnabled ? onOrderPressed : null,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: isEnabled 
              ? Theme.of(context).primaryColor 
              : AppTheme.textLight,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isEnabled && summary.hasUnavailableItems)
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 20,
                ),
              ),
            Text(
              _getButtonText(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (isEnabled) ...[
              const SizedBox(width: 8),
              Text(
                '(${summary.totalQuantity}개)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getButtonText() {
    if (summary.totalItems == 0) {
      return '주문할 상품이 없습니다';
    }
    
    if (summary.hasUnavailableItems) {
      return '품절 상품이 포함되어 있습니다';
    }
    
    return '주문하기';
  }
}