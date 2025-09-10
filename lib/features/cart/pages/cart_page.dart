import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/cart_model.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/responsive_layout.dart';
import '../providers/cart_provider.dart';
import '../../payment/pages/order_confirmation_page.dart';

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});

  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  @override
  void initState() {
    super.initState();
    // 페이지 로드 시 장바구니 데이터 로드
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartProvider.notifier).loadCartItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final cartSummary = ref.watch(cartSummaryProvider);

    return ResponsiveScaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(
        title: '장바구니',
        actions: [
          if (cartState.items.isNotEmpty)
            TextButton(
              onPressed: () => _showClearCartDialog(),
              child: Text(
                '전체삭제',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
        ],
      ),
      body: cartState.isLoading
          ? _buildLoadingState()
          : cartState.items.isEmpty
          ? _buildEmptyState()
          : _buildCartContent(),
      bottomNavigationBar: cartState.items.isNotEmpty
          ? _buildBottomBar(cartState)
          : null,
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildCartContent() {
    final cartState = ref.watch(cartProvider);

    if (cartState.error != null) {
      return _buildErrorState(cartState.error!);
    }

    return Column(
      children: [
        // 전체선택 체크박스
        _buildSelectAllSection(cartState),

        // 무료배송 안내 바
        _buildFreeShippingBanner(),

        // 장바구니 아이템 목록
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
              vertical: 16,
            ),
            itemCount: cartState.items.length,
            itemBuilder: (context, index) {
              final item = cartState.items[index];
              final isSelected = cartState.selectedItemIds.contains(item.id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildCartItemCard(item, isSelected),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSelectAllSection(CartState cartState) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border(
          bottom: BorderSide(color: AppTheme.dividerColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: cartState.isAllSelected,
            onChanged: (_) => ref.read(cartProvider.notifier).toggleSelectAll(),
            activeColor: AppTheme.primaryColor,
          ),
          Text(
            '전체선택 (${cartState.items.length})',
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          if (cartState.selectedItemIds.isNotEmpty)
            TextButton(
              onPressed: () => _showDeleteSelectedDialog(),
              child: Text(
                '선택삭제',
                style: AppTheme.bodySmall.copyWith(color: AppTheme.errorColor),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFreeShippingBanner() {
    final cartSummary = ref.watch(cartSummaryProvider);
    const freeShippingThreshold = 50000.0;
    final remaining = freeShippingThreshold - cartSummary.subtotal;

    if (remaining <= 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.local_shipping, color: Colors.green, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '🎉 무료배송 혜택을 받으실 수 있습니다!',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (remaining > 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.primaryColor.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.local_shipping_outlined,
              color: AppTheme.primaryColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                  children: [
                    const TextSpan(text: '무료배송까지 '),
                    TextSpan(
                      text: '${remaining.toStringAsFixed(0)}원',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const TextSpan(text: ' 남았어요!'),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildBottomBar(CartState cartState) {
    final cartSummary = ref.watch(cartSummaryProvider);

    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border(
          top: BorderSide(color: AppTheme.dividerColor, width: 0.5),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 주문 요약
            _buildSummaryInfo(cartSummary),

            const SizedBox(height: 16),

            // 주문하기 버튼
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed:
                    cartState.selectedItems.isNotEmpty &&
                        !cartSummary.hasUnavailableItems
                    ? () => _proceedToOrder()
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  '주문하기 (${cartState.selectedItems.length}개)',
                  style: AppTheme.buttonText.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryInfo(CartSummary summary) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor, width: 0.5),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('상품금액', style: AppTheme.bodyMedium),
              Text(summary.formattedSubtotal, style: AppTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('배송비', style: AppTheme.bodyMedium),
              Text(summary.formattedShippingFee, style: AppTheme.bodyMedium),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '총 결제금액',
                style: AppTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                summary.formattedFinalTotal,
                style: AppTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              '장바구니를 불러올 수 없습니다',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => ref.read(cartProvider.notifier).loadCartItems(),
              icon: const Icon(Icons.refresh),
              label: const Text('다시 시도'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: AppTheme.textLight,
          ),
          const SizedBox(height: 24),
          Text(
            '장바구니가 비어있습니다',
            style: AppTheme.headlineSmall.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '원하는 상품을 담아보세요',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textLight),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => context.go('/'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text('쇼핑 계속하기'),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemCard(CartItem item, bool isSelected) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 체크박스
              Checkbox(
                value: isSelected,
                onChanged: (_) => ref
                    .read(cartProvider.notifier)
                    .toggleItemSelection(item.id),
                activeColor: AppTheme.primaryColor,
              ),

              // 상품 이미지
              Container(
                width: 80,
                height: 80,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppTheme.backgroundColor,
                ),
                child: item.product?.mainImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item.product!.mainImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildImagePlaceholder(item.productName);
                          },
                        ),
                      )
                    : _buildImagePlaceholder(item.productName),
              ),

              // 상품 정보
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayName,
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    if (item.optionString != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.optionString!,
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],

                    const SizedBox(height: 8),
                    Text(
                      item.formattedTotalPrice,
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              // 삭제 버튼
              IconButton(
                onPressed: () => _showRemoveItemDialog(item),
                icon: const Icon(Icons.close),
                iconSize: 20,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 수량 조절
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.dividerColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: item.quantity > 1
                          ? () {
                              ref
                                  .read(cartProvider.notifier)
                                  .updateItemQuantity(
                                    itemId: item.id,
                                    quantity: item.quantity - 1,
                                  );
                            }
                          : null,
                      icon: const Icon(Icons.remove),
                      iconSize: 16,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${item.quantity}',
                        style: AppTheme.bodyMedium.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        ref
                            .read(cartProvider.notifier)
                            .updateItemQuantity(
                              itemId: item.id,
                              quantity: item.quantity + 1,
                            );
                      },
                      icon: const Icon(Icons.add),
                      iconSize: 16,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder(String productName) {
    final firstChar = productName.isNotEmpty
        ? productName.substring(0, 1)
        : '?';

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          firstChar,
          style: AppTheme.titleLarge.copyWith(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showRemoveItemDialog(CartItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('상품 삭제'),
        content: Text('${item.displayName}을(를) 장바구니에서 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(cartProvider.notifier).removeItem(item.id);
            },
            child: Text('삭제', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }

  void _showClearCartDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('장바구니 비우기'),
        content: const Text('장바구니의 모든 상품을 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('취소', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(cartProvider.notifier).clearCart();
            },
            child: Text('삭제', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }

  void _showDeleteSelectedDialog() {
    final selectedCount = ref.read(cartProvider).selectedItemIds.length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('선택상품 삭제'),
        content: Text('선택하신 $selectedCount개 상품을 장바구니에서 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(cartProvider.notifier).removeSelectedItems();
            },
            child: Text(
              '삭제',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  void _proceedToOrder() {
    final cartState = ref.read(cartProvider);
    final selectedItems = cartState.selectedItems;

    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('주문할 상품을 선택해주세요')));
      return;
    }

    // 주문 페이지로 이동
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderConfirmationPage(
          cartItemIds: selectedItems.map((item) => item.id).toList(),
        ),
      ),
    );
  }
}
