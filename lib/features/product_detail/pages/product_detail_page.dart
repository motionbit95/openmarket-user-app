import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/providers/product_provider.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/responsive_layout.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../widgets/product_image_gallery.dart';
import '../widgets/product_info_section.dart';
import '../widgets/product_review_section.dart';
import '../widgets/related_products_section.dart';
import '../widgets/product_detail_bottom_bar.dart';
import '../widgets/product_inquiry_section.dart';
import '../widgets/product_option_selector.dart';
import '../widgets/product_option_bottom_sheet.dart';
import '../../profile/providers/recently_viewed_provider.dart';

class ProductDetailPage extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  bool _isWished = false;
  int _quantity = 1;
  Map<String, String> _selectedOptions = {};
  bool _isShippingExpanded = false;
  bool _isNoticesExpanded = false;
  @override
  void initState() {
    super.initState();
    // 최근 본 상품에 기록
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recordRecentlyViewed();
    });
  }

  Future<void> _recordRecentlyViewed() async {
    try {
      // 로그인 상태 확인
      final authState = ref.read(authProvider);
      if (authState.user?.id == null) {
        return;
      }

      // 1초 후에 상품 정보를 확인하여 기록 (데이터 로딩 대기)
      await Future.delayed(const Duration(seconds: 1));

      final productAsync = ref.read(productDetailProvider(widget.productId));
      if (productAsync.hasValue) {
        final product = productAsync.value!;
        await _recordProductView(product);
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _recordProductView(Product product) async {
    try {
      // 로그인 상태 확인
      final authState = ref.read(authProvider);
      if (authState.user?.id == null) {
        return; // 로그인하지 않은 사용자는 기록하지 않음
      }

      final notifier = ref.read(recentlyViewedNotifierProvider.notifier);
      await notifier.addProduct(
        product.id,
        product.displayName,
        product.prices?.salePrice ?? 0,
        originalPrice: product.prices?.originalPrice,
        imageUrl: product.imageUrls.isNotEmpty ? product.imageUrls.first : null,
        categoryName: product.categoryCode,
        isAvailable: product.isAvailable,
      );
    } catch (e) {
      // Handle error silently
    }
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

                // 상품 상세 설명
                _buildProductDescription(context, product),

                const SizedBox(height: 24),

                // 배송정보 (Expand)
                _buildShippingInfoExpand(context, product),

                const SizedBox(height: 16),

                // 상품 고지사항 (Expand)
                _buildProductNoticesExpand(context, product),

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
        onAddToCart: () => _showOptionBottomSheet(product, false),
        onBuyNow: () => _showOptionBottomSheet(product, true),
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
          images:
              product.images?.map((img) => img.url).toList() ??
              [product.mainImage].whereType<String>().toList(),
          heroTag: 'product_${product.id}',
        ),
      ),
    );
  }

  Widget _buildProductDescription(BuildContext context, Product product) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
      ),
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
              children: product.tags!
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).primaryColor.withValues(alpha: 0.1),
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
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const ResponsiveScaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return ResponsiveScaffold(
      appBar: AppBar(title: const Text('상품 상세')),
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
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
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

  void _shareProduct(Product product) async {
    try {
      final shareText =
          '''
${product.productName}

${product.hasDiscount ? '할인가: ${product.formattedFinalPrice}' : '가격: ${product.formattedFinalPrice}'}
${product.description ?? ''}

오픈마켓에서 확인하세요!
''';

      // 실제 공유 기능은 share_plus 패키지를 사용하거나 플랫폼별 구현
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.productName} 공유됨 (${shareText.length}자)'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('공유 실패: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _toggleWishlist(Product product) async {
    // 로그인 확인
    final authState = ref.read(authProvider);
    if (!authState.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.login, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              const Text('찜 목록 이용을 위해 로그인이 필요합니다'),
            ],
          ),
          backgroundColor: AppTheme.primaryColor,
          action: SnackBarAction(
            label: '로그인',
            textColor: Colors.white,
            onPressed: () {
              context.push('/login');
            },
          ),
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    try {
      // 실제로는 위시리스트 provider를 사용해야 함
      // await ref.read(wishlistProvider.notifier).toggle(product.id);

      setState(() {
        _isWished = !_isWished;
      });

      final message = _isWished ? '찜 목록에 추가되었습니다' : '찜 목록에서 제거되었습니다';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                _isWished ? Icons.favorite : Icons.favorite_border,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(message),
            ],
          ),
          backgroundColor: _isWished
              ? AppTheme.saleColor
              : AppTheme.textSecondary,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('찜 목록 처리 실패: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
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
      await ref
          .read(cartProvider.notifier)
          .addToCart(
            product: product,
            quantity: _quantity,
            options: _selectedOptions.isNotEmpty ? _selectedOptions : null,
          );

      // 성공 메시지
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${product.displayName} ${_quantity}개가 장바구니에 추가되었습니다',
            ),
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

  void _buyNow(
    Product product,
    int quantity,
    Map<String, String> options,
  ) async {
    try {
      // 실제로는 주문 페이지로 네비게이션
      // context.push('/order', extra: {
      //   'products': [{'product': product, 'quantity': quantity, 'options': options}]
      // });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.flash_on, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${product.productName} ${quantity}개 - 총 ${NumberFormat('#,###원').format((product.finalPrice * quantity).toInt())}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          backgroundColor: AppTheme.primaryColor,
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: '주문하기',
            textColor: Colors.white,
            onPressed: () {
              // 실제 주문 처리 또는 주문 페이지로 이동
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('주문 페이지로 이동')));
            },
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('구매 처리 실패: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _showOptionBottomSheet(Product product, bool isBuyNow) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductOptionBottomSheet(
        product: product,
        initialQuantity: _quantity,
        isBuyNow: isBuyNow,
        onConfirm: (quantity, options) {
          if (isBuyNow) {
            _buyNow(product, quantity, options);
          } else {
            setState(() {
              _quantity = quantity;
              _selectedOptions = options;
            });
            _addToCart(product);
          }
        },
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
        margin: const EdgeInsets.symmetric(
          horizontal: AppConstants.defaultPadding,
        ),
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
                  onPressed: _quantity > 1
                      ? () {
                          setState(() {
                            _quantity--;
                          });
                        }
                      : null,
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

  Widget _buildShippingInfoExpand(BuildContext context, Product product) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isShippingExpanded = !_isShippingExpanded;
              });
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    size: 20,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '배송정보',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    turns: _isShippingExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: Container(),
            secondChild: Container(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  _buildShippingDetailRow(context, '배송 방법', '택배'),
                  _buildShippingDetailRow(
                    context,
                    '배송비',
                    product.freeShipping == true ? '무료' : '조건부 무료 (32,506원 이상)',
                  ),
                  _buildShippingDetailRow(context, '배송 시간', '당일발송'),
                  _buildShippingDetailRow(context, '출발지', '서울시 강남구'),
                  _buildShippingDetailRow(context, '도서산간', '배송 가능'),
                ],
              ),
            ),
            crossFadeState: _isShippingExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildProductNoticesExpand(BuildContext context, Product product) {
    final notices = [
      {'name': '제조사', 'value': product.manufacturer ?? '정보 없음'},
      {'name': '제조국', 'value': '대한민국'},
      {'name': '품목신고번호', 'value': 'B123456789'},
      {'name': 'A/S 책임자', 'value': '고객센터 1588-1234'},
      {'name': '교환/반품', 'value': '상품 수령 후 7일 이내'},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isNoticesExpanded = !_isNoticesExpanded;
              });
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '상품 고지사항',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    turns: _isNoticesExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: Container(),
            secondChild: Container(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  ...notices
                      .map(
                        (notice) => _buildNoticeRow(
                          context,
                          notice['name']!,
                          notice['value']!,
                        ),
                      )
                      .toList(),
                ],
              ),
            ),
            crossFadeState: _isNoticesExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildShippingDetailRow(
    BuildContext context,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeRow(BuildContext context, String name, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              name,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
