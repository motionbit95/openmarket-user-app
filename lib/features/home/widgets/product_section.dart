import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/widgets/product_card.dart';

class ProductSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Product> products;
  final bool isLoading;
  final VoidCallback? onViewAll;
  final bool showDiscountOnly;
  final bool showViewAllButton;

  const ProductSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.products,
    this.isLoading = false,
    this.onViewAll,
    this.showDiscountOnly = false,
    this.showViewAllButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                if (onViewAll != null && showViewAllButton && !isLoading && products.isNotEmpty)
                  GestureDetector(
                    onTap: onViewAll,
                    child: Text(
                      '더보기',
                      style: TextStyle(
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          
          // 상품 리스트
          if (isLoading)
            _buildLoadingIndicator()
          else if (products.isEmpty)
            _buildEmptyState(context)
          else
            _buildProductList(),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemCount: 6,
        itemBuilder: (context, index) => _buildShimmerCard(),
      ),
    );
  }

  Widget _buildShimmerCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 12,
                    width: double.infinity,
                    color: Colors.grey[200],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 12,
                    width: 80,
                    color: Colors.grey[200],
                  ),
                  const Spacer(),
                  Container(
                    height: 16,
                    width: 100,
                    color: Colors.grey[200],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    // 최근 본 상품 섹션인지 확인
    final isRecentlyViewed = title.contains('최근 본 상품');
    
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isRecentlyViewed ? Icons.history : Icons.shopping_bag_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            isRecentlyViewed ? '최근 본 상품이 없습니다' : '상품이 없습니다',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isRecentlyViewed ? '상품을 둘러보고 나만의 쇼핑 기록을 만들어보세요' : '곧 새로운 상품을 준비할 예정입니다',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList() {
    final displayProducts = showDiscountOnly 
        ? products.where((product) => product.hasDiscount).toList()
        : products;

    if (displayProducts.isEmpty) {
      return Builder(
        builder: (BuildContext context) => _buildEmptyState(context),
      );
    }

    // 2열 그리드로 변경 - 6개까지만 표시 (3행 x 2열)
    final gridProducts = displayProducts.take(6).toList();

    return ProductGrid(
      products: gridProducts,
      crossAxisCount: 2,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      crossAxisSpacing: 8,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
    );
  }
}