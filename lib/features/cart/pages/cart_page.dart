import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/cart_item_model.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary_section.dart';
import '../widgets/cart_empty_state.dart';
import '../widgets/cart_app_bar.dart';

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

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CartAppBar(
        itemCount: cartState.items.length,
        selectedCount: cartState.selectedItemIds.length,
        onSelectAll: () => ref.read(cartProvider.notifier).toggleSelectAll(),
        onDeleteSelected: cartState.selectedItemIds.isNotEmpty
            ? () => _showDeleteSelectedDialog()
            : null,
        isAllSelected: cartState.isAllSelected,
      ),
      body: cartState.isLoading
          ? _buildLoadingState()
          : cartState.items.isEmpty
              ? const CartEmptyState()
              : _buildCartContent(),
      bottomNavigationBar: cartState.items.isNotEmpty
          ? _buildBottomBar(cartSummary)
          : null,
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildCartContent() {
    final cartState = ref.watch(cartProvider);

    if (cartState.error != null) {
      return _buildErrorState(cartState.error!);
    }

    return Column(
      children: [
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
                child: CartItemCard(
                  item: item,
                  isSelected: isSelected,
                  onSelectionChanged: (selected) {
                    ref.read(cartProvider.notifier).toggleItemSelection(item.id);
                  },
                  onQuantityChanged: (quantity) {
                    ref.read(cartProvider.notifier).updateItemQuantity(
                      itemId: item.id,
                      quantity: quantity,
                    );
                  },
                  onRemove: () => _showRemoveItemDialog(item),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFreeShippingBanner() {
    final totalSummary = ref.watch(cartTotalSummaryProvider);
    const freeShippingThreshold = 50000.0;
    final remaining = totalSummary.getRemainingForFreeShipping(
      freeShippingThreshold: freeShippingThreshold,
    );

    if (remaining <= 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.successColor.withValues(alpha: 0.1),
              AppTheme.successColor.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.successColor.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.local_shipping,
              color: AppTheme.successColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '🎉 무료배송 혜택을 받으실 수 있습니다!',
                style: TextStyle(
                  color: AppTheme.successColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor.withValues(alpha: 0.1),
            Theme.of(context).primaryColor.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.local_shipping_outlined,
            color: Theme.of(context).primaryColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  const TextSpan(text: '무료배송까지 '),
                  TextSpan(
                    text: totalSummary.getFormattedRemainingForFreeShipping(
                      freeShippingThreshold: freeShippingThreshold,
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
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

  Widget _buildBottomBar(CartSummary summary) {
    if (summary.totalItems == 0) {
      return const SizedBox.shrink();
    }

    return CartSummarySection(
      summary: summary,
      onOrderPressed: summary.hasUnavailableItems
          ? null
          : () => _proceedToOrder(),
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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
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

  void _showRemoveItemDialog(CartItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('상품 삭제'),
        content: Text('${item.product.productName}을(를) 장바구니에서 삭제하시겠습니까?'),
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
            child: Text(
              '삭제',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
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
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _proceedToOrder() {
    final selectedItems = ref.read(selectedCartItemsProvider);
    
    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('주문할 상품을 선택해주세요'),
        ),
      );
      return;
    }

    // 주문 페이지로 이동
    context.push('/order', extra: selectedItems);
  }
}