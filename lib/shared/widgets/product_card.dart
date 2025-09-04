import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../models/product_model.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final bool showDiscount;
  final bool showRating;
  final ProductCardStyle style;
  final bool showWishlist;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.showDiscount = true,
    this.showRating = true,
    this.style = ProductCardStyle.standard,
    this.showWishlist = true,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isWishlisted = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap ?? () => _navigateToProductDetail(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProductImage(context),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildProductName(context),
                  const SizedBox(height: 2),
                  if (widget.showRating && widget.product.reviewCount > 0)
                    _buildRating(context),
                  const Spacer(),
                  _buildPriceSection(context),
                  if (_buildSellerInfo(context) is! SizedBox) ...[
                    const SizedBox(height: 2),
                    _buildSellerInfo(context),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0, // 정방형 비율
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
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
                              color: AppTheme.primaryColor,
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
          if (widget.showWishlist)
            _buildWishlistButton(context),
          if (!widget.product.isInStock)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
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
            ),
        ],
      ),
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
              widget.product.displayName.isNotEmpty ? widget.product.displayName.substring(0, 1) : '?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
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
        children: [
          if (widget.product.isNewProduct == true)
            _buildBadge(
              context,
              'NEW',
              AppTheme.newColor,
              Colors.white,
            ),
          if (widget.product.isFeatured == true)
            _buildBadge(
              context,
              'HOT',
              AppTheme.accentColor,
              Colors.black,
            ),
        ].map((widget) => 
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: widget,
          )
        ).toList(),
      ),
    );
  }

  Widget _buildWishlistButton(BuildContext context) {
    return Positioned(
      top: 8,
      right: 8,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isWishlisted = !_isWishlisted;
          });
          // TODO: 찜 목록 API 연동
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
            _isWishlisted ? Icons.favorite : Icons.favorite_border,
            size: 18,
            color: _isWishlisted ? Colors.red : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(BuildContext context, String text, Color backgroundColor, Color textColor) {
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

  Widget _buildProductName(BuildContext context) {
    return Text(
      widget.product.productName.isNotEmpty ? widget.product.productName : '상품명 없음',
      style: AppTheme.bodySmall.copyWith(
        fontWeight: FontWeight.w500,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildRating(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star_rounded,
          size: 12,
          color: AppTheme.accentColor,
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            widget.product.ratingString,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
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
              fontSize: 11,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceSection(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.product.hasDiscount) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                decoration: BoxDecoration(
                  color: AppTheme.saleColor,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  '${widget.product.formattedDiscountRate}',
                  style: AppTheme.bodySmall.copyWith(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  widget.product.formattedPrice,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textTertiary,
                    decoration: TextDecoration.lineThrough,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 1),
        ],
        Text(
          widget.product.formattedFinalPrice,
          style: AppTheme.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildSellerInfo(BuildContext context) {
    // 판매자 정보 (manufacturer 사용)
    final seller = widget.product.manufacturer ?? widget.product.brand ?? '';
    if (seller.isEmpty) return const SizedBox.shrink();
    
    return Text(
      seller,
      style: AppTheme.bodySmall.copyWith(
        color: AppTheme.textTertiary,
        fontSize: 11,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildShippingBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.freeShippingColor.withValues(alpha: 0.1),
            AppTheme.successColor.withValues(alpha: 0.08),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.freeShippingColor.withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_shipping_outlined,
            size: 10,
            color: AppTheme.freeShippingColor,
          ),
          const SizedBox(width: 3),
          Text(
            '무료배송',
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.freeShippingColor,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToProductDetail(BuildContext context) {
    context.push('/product/${widget.product.id}');
  }
}

// 상품 카드 스타일
enum ProductCardStyle {
  standard,  // 기본 크기
  large,     // 큰 크기
  compact,   // 작은 크기
}

// 수평 스크롤용 상품 카드
class HorizontalProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final double width;

  const HorizontalProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.width = 170,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ProductCard(
        product: product,
        onTap: onTap,
        style: ProductCardStyle.compact,
      ),
    );
  }
}

// 리스트 형태의 상품 카드
class ListProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ListProductCard({
    super.key,
    required this.product,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => context.push('/product/${product.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            // 상품 이미지
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: product.mainImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        product.mainImage!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: AppTheme.surfaceVariant,
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                              color: AppTheme.surfaceVariant,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.shopping_bag_outlined,
                                      size: 24,
                                      color: AppTheme.textSecondary,
                                    ),
                                    Text(
                                      product.displayName.isNotEmpty ? product.displayName.substring(0, 1) : '?',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      ),
                    )
                  : Container(
                      color: AppTheme.surfaceVariant,
                      child: Center(
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          size: 32,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            
            // 상품 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  
                  if (product.reviewCount > 0) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: AppTheme.accentColor,
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            product.ratingString,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '(${product.reviewCountString})',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textLight,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  
                  // 가격
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (product.hasDiscount) ...[
                        Flexible(
                          child: Text(
                            product.formattedPrice,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textLight,
                              decoration: TextDecoration.lineThrough,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          product.formattedFinalPrice,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: product.hasDiscount 
                                ? AppTheme.saleColor 
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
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

// 반응형 상품 카드 - 콘텐츠에 맞춰 높이 조절
class ResponsiveProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final bool showDiscount;
  final bool showRating;
  final bool showWishlist;

  const ResponsiveProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.showDiscount = true,
    this.showRating = true,
    this.showWishlist = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => context.push('/product/${product.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppTheme.shadowColor.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지는 고정 비율 유지
            _buildProductImage(context),
            
            // 텍스트 정보는 제한된 공간에서 안전하게 처리
            Flexible(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 상품명 (최대 2줄)
                    _buildProductName(context),
                    
                    // 평점 (있을 경우만)
                    if (showRating && product.reviewCount > 0) ...[
                      const SizedBox(height: 3),
                      _buildRating(context),
                    ],
                    
                    // 여백 추가
                    const SizedBox(height: 6),
                    
                    // 가격 정보
                    _buildPriceSection(context),
                    
                    // 판매자 정보 (공간이 있을 때만)
                    if (_buildSellerInfo(context) is! SizedBox)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: _buildSellerInfo(context),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(11),
                topRight: Radius.circular(11),
              ),
              child: product.mainImage != null
                  ? Image.network(
                      product.mainImage!,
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
                              color: AppTheme.primaryColor,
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
          if (showWishlist) _buildWishlistButton(context),
          if (!product.isInStock) _buildSoldOutOverlay(),
        ],
      ),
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
              product.displayName.isNotEmpty ? product.displayName.substring(0, 1) : '?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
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
        children: [
          if (product.isNewProduct == true)
            _buildBadge('NEW', AppTheme.newColor, Colors.white),
          if (product.isFeatured == true)
            _buildBadge('HOT', AppTheme.accentColor, Colors.black),
        ].map((widget) => 
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: widget,
          )
        ).toList(),
      ),
    );
  }

  Widget _buildWishlistButton(BuildContext context) {
    return Positioned(
      top: 8,
      right: 8,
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
          Icons.favorite_border,
          size: 16,
          color: Colors.grey[600],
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
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withValues(alpha: 0.4),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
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

  Widget _buildProductName(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 34), // 2줄 최대 높이 제한
      child: Text(
        product.productName.isNotEmpty ? product.productName : '상품명 없음',
        style: AppTheme.bodySmall.copyWith(
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildRating(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 16), // 높이 제한
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: 11,
            color: AppTheme.accentColor,
          ),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              product.ratingString,
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              '(${product.reviewCountString})',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textTertiary,
                fontSize: 11,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 40), // 가격 영역 높이 제한
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.hasDiscount && showDiscount) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppTheme.saleColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    product.formattedDiscountRate ?? '0%',
                    style: AppTheme.bodySmall.copyWith(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    product.formattedPrice,
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textTertiary,
                      decoration: TextDecoration.lineThrough,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 1),
          ],
          Text(
            product.formattedFinalPrice,
            style: AppTheme.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: product.hasDiscount ? AppTheme.saleColor : Colors.black,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSellerInfo(BuildContext context) {
    final seller = product.manufacturer ?? product.brand ?? '';
    if (seller.isEmpty) return const SizedBox.shrink();
    
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 14), // 높이 제한
      child: Text(
        seller,
        style: AppTheme.bodySmall.copyWith(
          color: AppTheme.textTertiary,
          fontSize: 11,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

// 그리드용 상품 카드 (기존 호환성 유지)
class GridProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const GridProductCard({
    super.key,
    required this.product,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveProductCard(
      product: product,
      onTap: onTap,
    );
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
        final availableWidth = constraints.maxWidth - 
            (padding?.horizontal ?? 32) - 
            (crossAxisSpacing * (crossAxisCount - 1));
        final cardWidth = availableWidth / crossAxisCount;
        
        // 카드 높이를 너비 기반으로 계산 (더 적절한 비율)
        final minCardHeight = cardWidth * 1.5; // 1:1.5 비율로 조정
        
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