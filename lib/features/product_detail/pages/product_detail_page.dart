import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/providers/product_provider.dart';
import '../widgets/product_image_gallery.dart';
import '../widgets/product_info_section.dart';
import '../widgets/product_review_section.dart';
import '../widgets/related_products_section.dart';

class ProductDetailPage extends ConsumerStatefulWidget {
  final String productId;
  
  const ProductDetailPage({
    super.key,
    required this.productId,
  });

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  bool _isWished = false;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    // 최근 본 상품에 기록
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productServiceProvider).recordRecentlyViewed(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.productId));

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: productAsync.when(
        data: (product) => _buildProductDetail(context, product),
        loading: () => _buildLoadingState(),
        error: (error, stackTrace) => _buildErrorState(context, error),
      ),
    );
  }

  Widget _buildProductDetail(BuildContext context, Product product) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 커스텀 앱바
          _buildSliverAppBar(context, product),
          
          // 상품 상세 내용
          SliverToBoxAdapter(
            child: Column(
              children: [
                // 상품 정보 섹션
                ProductInfoSection(
                  product: product,
                  quantity: _quantity,
                  onQuantityChanged: (quantity) {
                    setState(() {
                      _quantity = quantity;
                    });
                  },
                ),
                
                const SizedBox(height: 24),
                
                // 상품 상세 설명
                _buildProductDescription(context, product),
                
                const SizedBox(height: 24),
                
                // 리뷰 섹션
                ProductReviewSection(productId: product.id),
                
                const SizedBox(height: 24),
                
                // 연관 상품 섹션
                RelatedProductsSection(productId: product.id),
                
                const SizedBox(height: 100), // 하단 버튼 여백
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: ProductDetailBottomBar(
        product: product,
        quantity: _quantity,
        onAddToCart: () => _addToCart(product),
        onBuyNow: () => _buyNow(product),
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, Product product) {
    return SliverAppBar(
      expandedHeight: 400,
      pinned: true,
      backgroundColor: AppTheme.backgroundColor,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: () => _shareProduct(product),
          ),
        ),
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            icon: Icon(
              _isWished ? Icons.favorite : Icons.favorite_border,
              color: _isWished ? AppTheme.saleColor : Colors.white,
            ),
            onPressed: () {
              setState(() {
                _isWished = !_isWished;
              });
              _toggleWishlist(product);
            },
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: ProductImageGallery(
          images: product.images ?? [product.mainImage].whereType<String>().toList(),
          heroTag: 'product_${product.id}',
        ),
      ),
    );
  }

  Widget _buildProductDescription(BuildContext context, Product product) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '상품 상세정보',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            product.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              height: 1.6,
            ),
          ),
          
          if (product.tags != null && product.tags!.isNotEmpty) ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: product.tags!.map((tag) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '#$tag',
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('상품 상세'),
      ),
      body: Center(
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
              '상품을 불러올 수 없습니다',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref.refresh(productDetailProvider(widget.productId));
              },
              child: const Text('다시 시도'),
            ),
          ],
        ),
      ),
    );
  }

  void _shareProduct(Product product) {
    // 상품 공유 기능 구현
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.productName} 공유 기능 준비중입니다')),
    );
  }

  void _toggleWishlist(Product product) {
    // 찜 목록 토글 기능 구현
    final message = _isWished ? '찜 목록에 추가되었습니다' : '찜 목록에서 제거되었습니다';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _addToCart(Product product) {
    // 장바구니 추가 기능 구현
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.productName} ${_quantity}개가 장바구니에 추가되었습니다'),
        action: SnackBarAction(
          label: '장바구니 보기',
          onPressed: () {
            // 장바구니 페이지로 이동
          },
        ),
      ),
    );
  }

  void _buyNow(Product product) {
    // 바로 구매 기능 구현
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.productName} ${_quantity}개 구매 페이지로 이동'),
      ),
    );
  }
}

// 하단 액션 버튼 위젯
class ProductDetailBottomBar extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.only(
        left: AppConstants.defaultPadding,
        right: AppConstants.defaultPadding,
        top: AppConstants.defaultPadding,
        bottom: AppConstants.defaultPadding + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 가격 정보
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (product.hasDiscount) ...[
                        Text(
                          product.formattedPrice,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: AppTheme.textLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        product.formattedFinalPrice,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: product.hasDiscount 
                              ? AppTheme.saleColor 
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                if (product.hasDiscount)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.saleColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${product.formattedDiscountRate} 할인',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 액션 버튼들
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: product.isAvailable ? onAddToCart : null,
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text('장바구니'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: product.isAvailable ? onBuyNow : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      product.isAvailable ? '바로 구매' : '품절',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}