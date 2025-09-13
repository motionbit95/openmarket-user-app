import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../models/product_model.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final Function(String)? onWishlistToggle;
  final bool showDiscount;
  final bool showRating;
  final ProductCardStyle style;
  final bool showWishlist;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onWishlistToggle,
    this.showDiscount = true,
    this.showRating = true,
    this.style = ProductCardStyle.standard,
    this.showWishlist = true,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with TickerProviderStateMixin {
  bool _isWishlisted = false;
  late AnimationController _pressAnimationController;
  late AnimationController _wishlistAnimationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _wishlistScaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _wishlistAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _pressAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _wishlistScaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _wishlistAnimationController,
        curve: Curves.elasticOut,
      ),
    );
  }

  @override
  void dispose() {
    _pressAnimationController.dispose();
    _wishlistAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Semantics(
            label:
                '${widget.product.productName} 상품, 가격 ${widget.product.formattedFinalPrice}${widget.product.hasDiscount ? ', 할인가' : ''}',
            button: true,
            child: GestureDetector(
              onTapDown: (_) => _onTapDown(),
              onTapUp: (_) => _onTapUp(),
              onTapCancel: () => _onTapUp(),
              // 상품카드 전체에서 찜버튼 제외하고만 상세로 이동
              onTap: (widget.showWishlist)
                  ? (null)
                  : (widget.onTap ?? () => _navigateToProductDetail(context)),
              behavior: HitTestBehavior.opaque,
              child: _CardTapBlocker(
                onTap: widget.onTap ?? () => _navigateToProductDetail(context),
                child: child!,
              ),
            ),
          ),
        );
      },
      child: _buildCardContent(),
    );
  }

  void _onTapDown() {
    _pressAnimationController.forward();
  }

  void _onTapUp() {
    _pressAnimationController.reverse();
  }

  Widget _buildCardContent() {
    // 이미지와 텍스트 영역을 1:1로 구성
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 이미지와 찜버튼만 따로 GestureDetector로 감싸지 않음
        AspectRatio(aspectRatio: 1.0, child: _buildProductImage(context)),
        _buildTextSection(context),
      ],
    );
  }

  Widget _buildProductImage(BuildContext context) {
    return Stack(
      children: [
        // 이미지 영역을 4모서리 둥글게 1:1 비율로 수정
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: widget.product.mainImage != null
                ? Hero(
                    tag: 'product-image-${widget.product.id}',
                    child: Image.network(
                      widget.product.mainImage!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: AppTheme.surfaceVariant,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 32,
                                  height: 32,
                                  child: CircularProgressIndicator(
                                    value:
                                        loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                  .cumulativeBytesLoaded /
                                              loadingProgress
                                                  .expectedTotalBytes!
                                        : null,
                                    strokeWidth: 3,
                                    color: Colors.black87,
                                    backgroundColor: Colors.black87
                                        .withValues(alpha: 0.2),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '로딩중...',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          _buildImagePlaceholder(context),
                    ),
                  )
                : _buildImagePlaceholder(context),
          ),
        ),
        _buildBadges(context),
        if (widget.showWishlist) _buildWishlistButton(context),
        if (!widget.product.isInStock)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '품절',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImagePlaceholder(BuildContext context) {
    return Container(
      color: AppTheme.surfaceVariant,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 32,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 4),
            Text(
              widget.product.displayName.isNotEmpty
                  ? widget.product.displayName.substring(0, 1)
                  : '?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadges(BuildContext context) {
    return Positioned(
      top: 12,
      left: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:
            [
                  if (widget.product.isNewProduct == true)
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 500),
                      tween: Tween(begin: 0.0, end: 1.0),
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Opacity(
                            opacity: value,
                            child: _buildBadge(
                              context,
                              'NEW',
                              AppTheme.newColor,
                              Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  if (widget.product.isFeatured == true)
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 700),
                      tween: Tween(begin: 0.0, end: 1.0),
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Opacity(
                            opacity: value,
                            child: _buildBadge(
                              context,
                              'HOT',
                              AppTheme.accentColor,
                              Colors.black,
                            ),
                          ),
                        );
                      },
                    ),
                ]
                .map(
                  (widget) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: widget,
                  ),
                )
                .toList(),
      ),
    );
  }

  Widget _buildWishlistButton(BuildContext context) {
    // 찜버튼만 따로 GestureDetector로 감싸서 이벤트 분리
    return Positioned(
      top: 12,
      right: 12,
      child: AnimatedBuilder(
        animation: _wishlistScaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _wishlistScaleAnimation.value,
            child: child,
          );
        },
        child: Semantics(
          label: _isWishlisted ? '찜 목록에서 제거' : '찜 목록에 추가',
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              setState(() {
                _isWishlisted = !_isWishlisted;
              });
              _wishlistAnimationController.forward().then((_) {
                _wishlistAnimationController.reverse();
              });
              // Wishlist functionality - to be integrated with backend API
              if (widget.onWishlistToggle != null) {
                widget.onWishlistToggle!(widget.product.id);
              }
              _showWishlistFeedback();
            },
            onTapDown: (details) {}, // 이벤트 분리용
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isWishlisted ? Icons.favorite : Icons.favorite_border,
                size: 20,
                color: _isWishlisted ? Colors.black87 : Colors.grey[500],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showWishlistFeedback() {
    if (_isWishlisted) {
      // 찜 목록에 추가된 경우 - 찜 목록으로 이동 옵션
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.favorite, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Expanded(child: Text('찜 목록에 추가되었습니다')),
            ],
          ),
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.black87,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          action: SnackBarAction(
            label: '찜 목록 보기',
            textColor: Colors.white,
            onPressed: () {
              // 찜 목록 페이지로 이동
              context.push('/profile/wishlist');
            },
          ),
        ),
      );
    } else {
      // 찜 목록에서 제거된 경우 - 장바구니로 이동 옵션
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.favorite_border, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Expanded(child: Text('찜 목록에서 제거되었습니다')),
            ],
          ),
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.grey[700],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          action: SnackBarAction(
            label: '장바구니에 담기',
            textColor: Colors.white,
            onPressed: () {
              // 장바구니에 상품 추가
              _addToCart();
            },
          ),
        ),
      );
    }
  }
  
  void _addToCart() {
    // 장바구니에 상품 추가 및 장바구니로 이동
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.shopping_cart, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            const Expanded(child: Text('장바구니에 추가되었습니다')),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
        action: SnackBarAction(
          label: '장바구니 보기',
          textColor: Colors.white,
          onPressed: () {
            // 장바구니 페이지로 이동
            context.push('/cart');
          },
        ),
      ),
    );
  }

  Widget _buildBadge(
    BuildContext context,
    String text,
    Color backgroundColor,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: AppTheme.bodySmall.copyWith(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildTextSection(BuildContext context) {
    // 텍스트 영역을 이미지와 1:1로 맞추고, 오버플로우 방지
    return Container(
      // 이미지와 동일한 너비를 유지
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 상품명 (최대 2줄, 크기 키움)
          Text(
            widget.product.productName.isNotEmpty
                ? widget.product.productName
                : '상품명 없음',
            style: AppTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w800,
              color: Colors.grey[900],
              height: 1.25,
              letterSpacing: -0.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          // 평점
          if (widget.showRating && widget.product.reviewCount > 0)
            _buildRating(context),
          if (widget.showRating && widget.product.reviewCount > 0)
            const SizedBox(height: 8),
          // 가격
          _buildPriceSection(context),
          // 판매자 정보
          if (_getSeller(context).isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              _getSeller(context),
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textTertiary,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRating(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 14, color: AppTheme.accentColor),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            widget.product.ratingString,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            '(${widget.product.reviewCountString})',
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textTertiary,
              fontSize: 12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceSection(BuildContext context) {
    final hasDiscount = widget.product.hasDiscount;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasDiscount && widget.showDiscount)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.saleColor,
                      AppTheme.saleColor.withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.saleColor.withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Text(
                  '${widget.product.formattedDiscountRate}',
                  style: AppTheme.bodySmall.copyWith(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.product.formattedPrice,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textTertiary,
                    decoration: TextDecoration.lineThrough,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        if (hasDiscount && widget.showDiscount) const SizedBox(height: 4),
        Text(
          widget.product.formattedFinalPrice,
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w900,
            color: hasDiscount ? AppTheme.saleColor : Colors.grey[900],
            letterSpacing: -0.5,
            fontSize: 20,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String _getSeller(BuildContext context) {
    final seller = (widget.product.manufacturer?.isNotEmpty == true)
        ? widget.product.manufacturer!
        : widget.product.brand;
    return seller;
  }

  void _navigateToProductDetail(BuildContext context) {
    context.push('/product/${widget.product.id}');
  }
}

// 상품 카드 스타일
enum ProductCardStyle {
  standard, // 기본 크기
  large, // 큰 크기
  compact, // 작은 크기
}

// 수평 스크롤용 상품 카드
class HorizontalProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final double width;

  const HorizontalProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.width = 180,
  });

  @override
  State<HorizontalProductCard> createState() => _HorizontalProductCardState();
}

class _HorizontalProductCardState extends State<HorizontalProductCard>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _elevationAnimation = Tween<double>(begin: 4.0, end: 8.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(scale: _scaleAnimation.value, child: child);
      },
      child: _buildCard(),
    );
  }

  Widget _buildCard() {
    return GestureDetector(
      onTapDown: (_) {
        _animationController.forward();
      },
      onTapUp: (_) {
        _animationController.reverse();
      },
      onTapCancel: () {
        _animationController.reverse();
      },
      onTap:
          widget.onTap ?? () => context.push('/product/${widget.product.id}'),
      child: Container(
        width: widget.width,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          // 부모에는 radius 없음
          // 그림자 제거
          // boxShadow: [
          //   BoxShadow(
          //     color: Colors.black.withValues(alpha: _isPressed ? 0.04 : 0.08),
          //     blurRadius: _elevationAnimation.value,
          //     offset: Offset(0, _elevationAnimation.value / 2),
          //   ),
          // ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지
            AspectRatio(
              aspectRatio: 1.0,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceVariant,
                  // 이미지에만 radius 적용
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    topRight: Radius.circular(14),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    topRight: Radius.circular(14),
                  ),
                  child: widget.product.mainImage != null
                      ? Image.network(
                          widget.product.mainImage!,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: AppTheme.surfaceVariant,
                              child: Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: AppTheme.surfaceVariant,
                                child: Center(
                                  child: Icon(
                                    Icons.shopping_bag_outlined,
                                    size: 24,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ),
                        )
                      : Container(
                          color: AppTheme.surfaceVariant,
                          child: Center(
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              size: 24,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                ),
              ),
            ),
            // 텍스트 정보
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.productName,
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.grey[900],
                      fontSize: 16,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.formattedFinalPrice,
                    style: AppTheme.titleLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      color: widget.product.hasDiscount
                          ? AppTheme.saleColor
                          : Colors.grey[900],
                      fontSize: 18,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

// 리스트 형태의 상품 카드
class ListProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final Function(String)? onWishlistToggle;

  const ListProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onWishlistToggle,
  });

  @override
  State<ListProductCard> createState() => _ListProductCardState();
}

class _ListProductCardState extends State<ListProductCard>
    with TickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;
  bool _isWishlisted = false;
  late AnimationController _wishlistAnimationController;
  late Animation<double> _wishlistScaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
    _wishlistAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _wishlistScaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _wishlistAnimationController,
        curve: Curves.elasticOut,
      ),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    _wishlistAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(scale: _scaleAnimation.value, child: child);
      },
      child: _buildCard(),
    );
  }

  Widget _buildCard() {
    return GestureDetector(
      onTapDown: (_) {
        _pressController.forward();
      },
      onTapUp: (_) {
        _pressController.reverse();
      },
      onTapCancel: () {
        _pressController.reverse();
      },
      onTap:
          widget.onTap ?? () => context.push('/product/${widget.product.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          // 부모에는 radius 없음
          border: Border.all(color: Colors.grey[200]!, width: 1),
          // 그림자 제거
          // boxShadow: [
          //   BoxShadow(
          //     color: Colors.black.withValues(alpha: _isPressed ? 0.04 : 0.06),
          //     blurRadius: _isPressed ? 6 : 12,
          //     offset: Offset(0, _isPressed ? 2 : 4),
          //   ),
          // ],
        ),
        child: Row(
          children: [
            // 상품 이미지
            Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceVariant,
                    // 이미지에만 radius 적용
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[100]!, width: 1),
                  ),
                  child: widget.product.mainImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Hero(
                            tag: 'list-product-${widget.product.id}',
                            child: Image.network(
                              widget.product.mainImage!,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      color: AppTheme.surfaceVariant,
                                      child: Center(
                                        child: SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    color: AppTheme.surfaceVariant,
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.shopping_bag_outlined,
                                            size: 28,
                                            color: AppTheme.textSecondary,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            widget
                                                    .product
                                                    .displayName
                                                    .isNotEmpty
                                                ? widget.product.displayName
                                                      .substring(0, 1)
                                                : '?',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                            ),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 32,
                                  color: AppTheme.textSecondary,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.product.displayName.isNotEmpty
                                      ? widget.product.displayName.substring(
                                          0,
                                          1,
                                        )
                                      : '?',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
                // 하트 버튼
                Positioned(
                  top: 8,
                  right: 8,
                  child: AnimatedBuilder(
                    animation: _wishlistScaleAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _wishlistScaleAnimation.value,
                        child: child,
                      );
                    },
                    child: Semantics(
                      label: _isWishlisted ? '찜 목록에서 제거' : '찜 목록에 추가',
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () {
                          setState(() {
                            _isWishlisted = !_isWishlisted;
                          });
                          _wishlistAnimationController.forward().then((_) {
                            _wishlistAnimationController.reverse();
                          });
                          // Wishlist functionality - to be integrated with backend API
                          if (widget.onWishlistToggle != null) {
                            widget.onWishlistToggle!(widget.product.id);
                          }
                          _showWishlistFeedback();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            _isWishlisted
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 18,
                            color: _isWishlisted
                                ? Colors.black87
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),

            // 상품 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.productName,
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.grey[900],
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  if (widget.product.reviewCount > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: AppTheme.accentColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.product.ratingString,
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.accentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '(${widget.product.reviewCountString})',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // 가격
                  Row(
                    children: [
                      if (widget.product.hasDiscount) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.saleColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            widget.product.formattedDiscountRate ?? '0%',
                            style: AppTheme.bodySmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.product.formattedPrice,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textTertiary,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.product.formattedFinalPrice,
                          style: AppTheme.titleLarge.copyWith(
                            fontWeight: FontWeight.w800,
                            color: widget.product.hasDiscount
                                ? AppTheme.saleColor
                                : Colors.grey[900],
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // 판매자 정보
                  if ((widget.product.manufacturer?.isNotEmpty == true
                          ? widget.product.manufacturer!
                          : widget.product.brand)
                      .isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      widget.product.manufacturer?.isNotEmpty == true
                          ? widget.product.manufacturer!
                          : widget.product.brand,
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // 오른쪽 화살표 아이콘
            const SizedBox(width: 12),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  void _showWishlistFeedback() {
    if (_isWishlisted) {
      // 찜 목록에 추가된 경우 - 찜 목록으로 이동 옵션
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.favorite, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Expanded(child: Text('찜 목록에 추가되었습니다')),
            ],
          ),
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.black87,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          action: SnackBarAction(
            label: '찜 목록 보기',
            textColor: Colors.white,
            onPressed: () {
              // 찜 목록 페이지로 이동
              context.push('/profile/wishlist');
            },
          ),
        ),
      );
    } else {
      // 찜 목록에서 제거된 경우 - 장바구니로 이동 옵션
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.favorite_border, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Expanded(child: Text('찜 목록에서 제거되었습니다')),
            ],
          ),
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.grey[700],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          action: SnackBarAction(
            label: '장바구니에 담기',
            textColor: Colors.white,
            onPressed: () {
              // 장바구니에 상품 추가
              _addToCart();
            },
          ),
        ),
      );
    }
  }
  
  void _addToCart() {
    // 장바구니에 상품 추가 및 장바구니로 이동
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.shopping_cart, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            const Expanded(child: Text('장바구니에 추가되었습니다')),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
        action: SnackBarAction(
          label: '장바구니 보기',
          textColor: Colors.white,
          onPressed: () {
            // 장바구니 페이지로 이동
            context.push('/cart');
          },
        ),
      ),
    );
  }
}

// 반응형 상품 카드 - 콘텐츠에 맞춰 높이 조절
class ResponsiveProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final Function(String)? onWishlistToggle;
  final bool showDiscount;
  final bool showRating;
  final bool showWishlist;

  const ResponsiveProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onWishlistToggle,
    this.showDiscount = true,
    this.showRating = true,
    this.showWishlist = true,
  });

  @override
  State<ResponsiveProductCard> createState() => _ResponsiveProductCardState();
}

class _ResponsiveProductCardState extends State<ResponsiveProductCard>
    with TickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _hoverController;
  late Animation<double> _elevationAnimation;
  bool _isWishlisted = false;
  late AnimationController _wishlistAnimationController;
  late Animation<double> _wishlistScaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _elevationAnimation = Tween<double>(begin: 2.0, end: 8.0).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeOutCubic),
    );
    _wishlistAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _wishlistScaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _wishlistAnimationController,
        curve: Curves.elasticOut,
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _wishlistAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: AnimatedBuilder(
        animation: _elevationAnimation,
        builder: (context, child) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: Colors.white,
              // 부모에는 radius 없음
              // 그림자 제거
              // boxShadow: [
              //   BoxShadow(
              //     color: Colors.black.withValues(alpha: 0.08),
              //     blurRadius: _elevationAnimation.value * 2,
              //     offset: Offset(0, _elevationAnimation.value / 2),
              //     spreadRadius: _elevationAnimation.value / 4,
              //   ),
              // ],
            ),
            child: child,
          );
        },
        child: _buildCard(),
      ),
    );
  }

  Widget _buildCard() {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap:
          widget.onTap ?? () => context.push('/product/${widget.product.id}'),
      behavior: HitTestBehavior.opaque,
      child: _CardTapBlocker(
        onTap:
            widget.onTap ?? () => context.push('/product/${widget.product.id}'),
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(aspectRatio: 1.0, child: _buildProductImage(context)),
              _buildTextSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppTheme.surfaceVariant,
            // 이미지에만 radius 적용
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.outline.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(11),
              topRight: Radius.circular(11),
            ),
            child: widget.product.mainImage != null
                ? Image.network(
                    widget.product.mainImage!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: AppTheme.surfaceVariant,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                            strokeWidth: 2,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) =>
                        _buildImagePlaceholder(context),
                  )
                : _buildImagePlaceholder(context),
          ),
        ),
        _buildBadges(context),
        if (widget.showWishlist) _buildWishlistButton(context),
        if (!widget.product.isInStock) _buildSoldOutOverlay(),
      ],
    );
  }

  Widget _buildImagePlaceholder(BuildContext context) {
    return Container(
      color: AppTheme.surfaceVariant,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 32,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 4),
            Text(
              widget.product.displayName.isNotEmpty
                  ? widget.product.displayName.substring(0, 1)
                  : '?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadges(BuildContext context) {
    return Positioned(
      top: 8,
      left: 8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:
            [
                  if (widget.product.isNewProduct == true)
                    _buildBadge('NEW', AppTheme.newColor, Colors.white),
                  if (widget.product.isFeatured == true)
                    _buildBadge('HOT', AppTheme.accentColor, Colors.black),
                ]
                .map(
                  (widget) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: widget,
                  ),
                )
                .toList(),
      ),
    );
  }

  Widget _buildWishlistButton(BuildContext context) {
    // 찜버튼만 따로 GestureDetector로 감싸서 이벤트 분리
    return Positioned(
      top: 8,
      right: 8,
      child: AnimatedBuilder(
        animation: _wishlistScaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _wishlistScaleAnimation.value,
            child: child,
          );
        },
        child: Semantics(
          label: _isWishlisted ? '찜 목록에서 제거' : '찜 목록에 추가',
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              setState(() {
                _isWishlisted = !_isWishlisted;
              });
              _wishlistAnimationController.forward().then((_) {
                _wishlistAnimationController.reverse();
              });
              // Wishlist functionality - to be integrated with backend API
              if (widget.onWishlistToggle != null) {
                widget.onWishlistToggle!(widget.product.id);
              }
              _showWishlistFeedback();
            },
            onTapDown: (details) {}, // 이벤트 분리용
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                _isWishlisted ? Icons.favorite : Icons.favorite_border,
                size: 16,
                color: _isWishlisted ? Colors.black87 : Colors.grey[600],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showWishlistFeedback() {
    if (_isWishlisted) {
      // 찜 목록에 추가된 경우 - 찜 목록으로 이동 옵션
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.favorite, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Expanded(child: Text('찜 목록에 추가되었습니다')),
            ],
          ),
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.black87,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          action: SnackBarAction(
            label: '찜 목록 보기',
            textColor: Colors.white,
            onPressed: () {
              // 찜 목록 페이지로 이동
              context.push('/profile/wishlist');
            },
          ),
        ),
      );
    } else {
      // 찜 목록에서 제거된 경우 - 장바구니로 이동 옵션
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.favorite_border, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Expanded(child: Text('찜 목록에서 제거되었습니다')),
            ],
          ),
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.grey[700],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          action: SnackBarAction(
            label: '장바구니에 담기',
            textColor: Colors.white,
            onPressed: () {
              // 장바구니에 상품 추가
              _addToCart();
            },
          ),
        ),
      );
    }
  }
  
  void _addToCart() {
    // 장바구니에 상품 추가 및 장바구니로 이동
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.shopping_cart, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            const Expanded(child: Text('장바구니에 추가되었습니다')),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
        action: SnackBarAction(
          label: '장바구니 보기',
          textColor: Colors.white,
          onPressed: () {
            // 장바구니 페이지로 이동
            context.push('/cart');
          },
        ),
      ),
    );
  }

  Widget _buildSoldOutOverlay() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: const Center(
        child: Text(
          '품절',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color backgroundColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: AppTheme.bodySmall.copyWith(
          color: textColor,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildTextSection(BuildContext context) {
    // 텍스트 영역을 이미지와 1:1로 맞추고, 오버플로우 방지
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 상품명 (최대 2줄, 크기 키움)
          Text(
            widget.product.productName.isNotEmpty
                ? widget.product.productName
                : '상품명 없음',
            style: AppTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w800,
              color: Colors.grey[900],
              height: 1.25,
              letterSpacing: -0.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          // 평점
          if (widget.showRating && widget.product.reviewCount > 0)
            _buildRating(context),
          if (widget.showRating && widget.product.reviewCount > 0)
            const SizedBox(height: 8),
          // 가격
          _buildPriceSection(context),
          // 판매자 정보
          if (_getSeller(context).isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              _getSeller(context),
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textTertiary,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRating(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 14, color: AppTheme.accentColor),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            widget.product.ratingString,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            '(${widget.product.reviewCountString})',
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textTertiary,
              fontSize: 12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceSection(BuildContext context) {
    final hasDiscount = widget.product.hasDiscount;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasDiscount && widget.showDiscount)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.saleColor,
                      AppTheme.saleColor.withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.saleColor.withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Text(
                  '${widget.product.formattedDiscountRate}',
                  style: AppTheme.bodySmall.copyWith(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.product.formattedPrice,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textTertiary,
                    decoration: TextDecoration.lineThrough,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        if (hasDiscount && widget.showDiscount) const SizedBox(height: 4),
        Text(
          widget.product.formattedFinalPrice,
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w900,
            color: hasDiscount ? AppTheme.saleColor : Colors.grey[900],
            letterSpacing: -0.5,
            fontSize: 20,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String _getSeller(BuildContext context) {
    final seller = (widget.product.manufacturer?.isNotEmpty == true)
        ? widget.product.manufacturer!
        : widget.product.brand;
    return seller;
  }
}

// 그리드용 상품 카드 (기존 호환성 유지)
class GridProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const GridProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ResponsiveProductCard(product: product, onTap: onTap);
  }
}

// 반응형 상품 그리드
class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final int crossAxisCount;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final double crossAxisSpacing;
  final double mainAxisSpacing;

  const ProductGrid({
    super.key,
    required this.products,
    this.crossAxisCount = 2,
    this.shrinkWrap = true,
    this.physics,
    this.padding,
    this.crossAxisSpacing = 12,
    this.mainAxisSpacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 2열 고정, 화면 너비에 맞춰 카드 크기 조절
        final availableWidth =
            constraints.maxWidth -
            (padding?.horizontal ?? 32) -
            (crossAxisSpacing * (crossAxisCount - 1));
        final cardWidth = availableWidth / crossAxisCount;

        // 카드 높이를 너비 기반으로 계산 (1:2 비율로 조정: 이미지1, 텍스트1)
        final minCardHeight = cardWidth * 2.0; // 1:2 비율

        return GridView.builder(
          shrinkWrap: shrinkWrap,
          physics: physics,
          padding: padding ?? const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: mainAxisSpacing,
            childAspectRatio: cardWidth / minCardHeight,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            return ResponsiveProductCard(product: products[index]);
          },
        );
      },
    );
  }
}

// 카드 전체를 탭할 때 하트(찜) 버튼 영역에서는 상세로 이동하지 않도록 막아주는 위젯
class _CardTapBlocker extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _CardTapBlocker({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        // GestureDetector로 하트 버튼 위치를 감지해서 상세 이동 막기
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // 하트 버튼 위치(오른쪽 상단 8,8, 크기 48x48, 하트만 보이게)
              return GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapDown: (details) {
                  final tapX = details.localPosition.dx;
                  final tapY = details.localPosition.dy;
                  // 하트 버튼 영역(오른쪽 상단 8,8, 크기 48x48)
                  final isInHeart =
                      tapX >= constraints.maxWidth - 56 &&
                      tapX <= constraints.maxWidth - 8 &&
                      tapY >= 8 &&
                      tapY <= 56;
                  if (!isInHeart) {
                    onTap();
                  }
                },
                onTap: () {},
                child: Container(),
              );
            },
          ),
        ),
      ],
    );
  }
}
