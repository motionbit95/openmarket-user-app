import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/providers/product_provider.dart';
import '../../../shared/widgets/responsive_layout.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../widgets/product_image_gallery.dart';
import '../widgets/product_info_section.dart';
import '../widgets/product_review_section.dart';
import '../widgets/related_products_section.dart';
import '../widgets/product_detail_bottom_bar.dart';
import '../widgets/product_inquiry_section.dart';
import '../widgets/product_option_selector.dart';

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
  Map<String, String> _selectedOptions = {};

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

    return ResponsiveScaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: productAsync.when(
        data: (product) => _buildProductDetail(context, product),
        loading: () => _buildLoadingState(),
        error: (error, stackTrace) => _buildErrorState(context, error),
      ),
    );
  }

  Widget _buildProductDetail(BuildContext context, Product product) {
    return ResponsiveScaffold(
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
                
                // 구매 옵션 섹션
                _buildPurchaseOptions(product),
                
                const SizedBox(height: 24),
                
                // 상품 상세 설명
                _buildProductDescription(context, product),
                
                const SizedBox(height: 24),
                
                // 리뷰 섹션
                ProductReviewSection(productId: product.id),
                
                const SizedBox(height: 24),
                
                // 상품 문의 섹션
                ProductInquirySection(productId: product.id),
                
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
          color: Colors.black.withValues(alpha: 0.5),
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
            color: Colors.black.withValues(alpha: 0.5),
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
            color: Colors.black.withValues(alpha: 0.5),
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
          images: product.images?.map((img) => img.url).toList() ?? 
                  [product.mainImage].whereType<String>().toList(),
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
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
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
            product.description ?? '상품 설명이 없습니다.',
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
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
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
    return const ResponsiveScaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return ResponsiveScaffold(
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

  void _addToCart(Product product) async {
    try {
      // 로딩 인디케이터 표시
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 12),
              Text('장바구니에 추가하는 중...'),
            ],
          ),
          duration: Duration(seconds: 2),
        ),
      );

      // 장바구니에 상품 추가
      await ref.read(cartProvider.notifier).addToCart(
        product: product,
        quantity: _quantity,
        options: _selectedOptions.isNotEmpty ? _selectedOptions : null,
      );

      // 성공 메시지
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${product.displayName} ${_quantity}개가 장바구니에 추가되었습니다'),
            backgroundColor: AppTheme.primaryColor,
            action: SnackBarAction(
              label: '장바구니 보기',
              textColor: Colors.white,
              onPressed: () {
                context.push('/cart');
              },
            ),
          ),
        );
      }
    } catch (e) {
      // 에러 시 메시지
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('장바구니 추가에 실패했습니다: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
            action: SnackBarAction(
              label: '다시 시도',
              textColor: Colors.white,
              onPressed: () => _addToCart(product),
            ),
          ),
        );
      }
    }
  }

  void _buyNow(Product product) {
    // 바로 구매 기능 구현
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.productName} ${_quantity}개 구매 페이지로 이동'),
      ),
    );
  }
  
  Widget _buildPurchaseOptions(Product product) {
    // 샘플 옵션 데이터 생성 (실제로는 API에서 가져와야 함)
    final List<ProductOption> options = [
      ProductOption(
        name: '사이즈',
        type: ProductOptionType.chips,
        isRequired: true,
        values: [
          ProductOptionValue(value: 'S'),
          ProductOptionValue(value: 'M'),
          ProductOptionValue(value: 'L'),
          ProductOptionValue(value: 'XL', extraPrice: 2000),
          ProductOptionValue(value: 'XXL', isAvailable: false),
        ],
      ),
      ProductOption(
        name: '컬러',
        type: ProductOptionType.dropdown,
        isRequired: true,
        values: [
          ProductOptionValue(value: '블랙'),
          ProductOptionValue(value: '화이트'),
          ProductOptionValue(value: '네이비'),
          ProductOptionValue(value: '그레이'),
        ],
      ),
    ];

    // 기본 상품인 경우 옵션이 없으면 수량만 표시
    if (options.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.dividerColor, width: 0.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '수량',
              style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: _quantity > 1 ? () {
                    setState(() {
                      _quantity--;
                    });
                  } : null,
                  icon: const Icon(Icons.remove),
                ),
                Text('$_quantity', style: AppTheme.bodyMedium),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _quantity++;
                    });
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return ProductOptionSelector(
      options: options,
      initialQuantity: _quantity,
      onOptionsChanged: (options) {
        setState(() {
          _selectedOptions = options;
        });
      },
      onQuantityChanged: (quantity) {
        setState(() {
          _quantity = quantity;
        });
      },
    );
  }
}

