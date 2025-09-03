import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/cart_item_model.dart';

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final bool isSelected;
  final Function(bool) onSelectionChanged;
  final Function(int) onQuantityChanged;
  final VoidCallback onRemove;

  const CartItemCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onSelectionChanged,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? Theme.of(context).primaryColor.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 선택 체크박스
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: GestureDetector(
                  onTap: () => onSelectionChanged(!isSelected),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? Theme.of(context).primaryColor 
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected 
                            ? Theme.of(context).primaryColor 
                            : AppTheme.textLight,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          )
                        : null,
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // 상품 이미지
              GestureDetector(
                onTap: () => context.push('/product/${item.product.id}'),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    image: item.product.mainImage != null
                        ? DecorationImage(
                            image: NetworkImage(item.product.mainImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: item.product.mainImage == null
                      ? const Icon(
                          Icons.image,
                          color: Colors.grey,
                          size: 32,
                        )
                      : null,
                ),
              ),
              
              const SizedBox(width: 12),
              
              // 상품 정보
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 상품명
                    GestureDetector(
                      onTap: () => context.push('/product/${item.product.id}'),
                      child: Text(
                        item.product.productName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    
                    if (item.product.brand != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.product.brand!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                    
                    const SizedBox(height: 8),
                    
                    // 가격 정보
                    _buildPriceSection(context),
                    
                    const SizedBox(height: 8),
                    
                    // 재고 상태
                    if (item.isOutOfStock)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '품절',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else if (item.quantity > item.product.stock)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.warningColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '재고 부족 (${item.product.stock}개 남음)',
                          style: TextStyle(
                            color: AppTheme.warningColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              // 삭제 버튼
              IconButton(
                onPressed: onRemove,
                icon: Icon(
                  Icons.close,
                  size: 20,
                  color: AppTheme.textLight,
                ),
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // 수량 조절 및 총 가격
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 수량 조절
              _buildQuantityControl(context),
              
              // 총 가격
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (item.hasDiscount) ...[
                    Text(
                      item.formattedOriginalTotalPrice,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: AppTheme.textLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    item.formattedTotalPrice,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: item.hasDiscount 
                          ? AppTheme.saleColor 
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection(BuildContext context) {
    return Row(
      children: [
        if (item.hasDiscount) ...[
          Text(
            item.product.formattedPrice,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              decoration: TextDecoration.lineThrough,
              color: AppTheme.textLight,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.saleColor,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${item.product.formattedDiscountRate}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
        const SizedBox(width: 4),
        Text(
          item.product.formattedFinalPrice,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: item.hasDiscount 
                ? AppTheme.saleColor 
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildQuantityControl(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildQuantityButton(
            context,
            Icons.remove,
            () {
              if (item.quantity > 1) {
                onQuantityChanged(item.quantity - 1);
              }
            },
            enabled: item.quantity > 1,
          ),
          Container(
            width: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '${item.quantity}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _buildQuantityButton(
            context,
            Icons.add,
            () {
              if (item.quantity < item.product.stock) {
                onQuantityChanged(item.quantity + 1);
              }
            },
            enabled: item.quantity < item.product.stock,
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton(
    BuildContext context,
    IconData icon,
    VoidCallback? onPressed,
    {required bool enabled}
  ) {
    return InkWell(
      onTap: enabled ? onPressed : null,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled 
              ? Theme.of(context).colorScheme.onSurface
              : AppTheme.textLight,
        ),
      ),
    );
  }
}