import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/product_model.dart';

class ProductDetailBottomBar extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const ProductDetailBottomBar({
    super.key,
    required this.product,
    required this.quantity,
    required this.onAddToCart,
    required this.onBuyNow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border(
          top: BorderSide(
            color: AppTheme.dividerColor,
            width: 0.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowColor.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // 가격 정보
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '총 가격',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (product.hasDiscount)
                        Text(
                          NumberFormat('#,###원').format((product.price * quantity).toInt()),
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textLight,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      if (product.hasDiscount) const SizedBox(width: 8),
                      Text(
                        NumberFormat('#,###원').format((product.finalPrice * quantity).toInt()),
                        style: AppTheme.headlineSmall.copyWith(
                          color: product.hasDiscount 
                              ? AppTheme.saleColor 
                              : AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  if (quantity > 1)
                    Text(
                      '(${product.formattedFinalPrice} × $quantity개)',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textTertiary,
                      ),
                    ),
                ],
              ),
            ),
            
            const SizedBox(width: 16),
            
            // 액션 버튼들
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  // 장바구니 담기 버튼
                  Expanded(
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppTheme.primaryColor,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Material(
                        color: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: product.isInStock ? onAddToCart : null,
                          borderRadius: BorderRadius.circular(12),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.shopping_cart_outlined,
                                  color: product.isInStock 
                                      ? AppTheme.primaryColor 
                                      : AppTheme.textLight,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '장바구니',
                                  style: AppTheme.buttonText.copyWith(
                                    color: product.isInStock 
                                        ? AppTheme.primaryColor 
                                        : AppTheme.textLight,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // 바로 구매 버튼
                  Expanded(
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: product.isInStock
                            ? LinearGradient(
                                colors: [
                                  AppTheme.primaryColor,
                                  AppTheme.primaryColor.withValues(alpha: 0.8),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              )
                            : null,
                        color: product.isInStock ? null : AppTheme.textLight,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: product.isInStock
                            ? [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: product.isInStock ? onBuyNow : null,
                          borderRadius: BorderRadius.circular(12),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  product.isInStock 
                                      ? Icons.flash_on 
                                      : Icons.block,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  product.isInStock ? '바로구매' : '품절',
                                  style: AppTheme.buttonText.copyWith(
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}