import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/providers/product_provider.dart';
import '../../../shared/models/product_model.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../shared/widgets/responsive_layout.dart';
import '../widgets/home_banner.dart';
import '../widgets/home_category_grid.dart';
import '../widgets/product_section.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    // 홈 화면 데이터 로드
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productProvider.notifier).loadHomeProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(productProvider.notifier).loadHomeProducts();
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 검색바
              _buildSearchBar(context),
              
              // 배너
              const HomeBanner(),
              
              // 카테고리 그리드
              const HomeCategoryGrid(),
              
              const SizedBox(height: AppConstants.largePadding),
              
              // 개인화 추천 상품
              Consumer(
                builder: (context, ref, child) {
                  final personalizedProducts = ref.watch(personalizedProductsProvider);
                  final isLoading = ref.watch(productProvider).isLoadingPersonalized;
                  
                  return ProductSection(
                    title: '🎯 맞춤 추천',
                    subtitle: '당신을 위한 특별한 상품들',
                    products: personalizedProducts,
                    isLoading: isLoading,
                    onViewAll: () => _navigateToSearch(context, '맞춤추천'),
                  );
                },
              ),
              
              // 인기 상품
              Consumer(
                builder: (context, ref, child) {
                  final popularProducts = ref.watch(popularProductsProvider);
                  final isLoading = ref.watch(productProvider).isLoadingPopular;
                  
                  return ProductSection(
                    title: '🔥 인기 상품',
                    subtitle: '지금 가장 핫한 아이템',
                    products: popularProducts,
                    isLoading: isLoading,
                    onViewAll: () => _navigateToSearch(context, '인기상품'),
                  );
                },
              ),
              
              // 신상품
              Consumer(
                builder: (context, ref, child) {
                  final newProducts = ref.watch(newProductsProvider);
                  final isLoading = ref.watch(productProvider).isLoadingNew;
                  
                  return ProductSection(
                    title: '✨ 신상품',
                    subtitle: '새로 출시된 따끈따끈한 상품',
                    products: newProducts,
                    isLoading: isLoading,
                    onViewAll: () => _navigateToSearch(context, '신상품'),
                  );
                },
              ),
              
              // 할인 상품
              Consumer(
                builder: (context, ref, child) {
                  final discountedProducts = ref.watch(discountedProductsProvider);
                  final isLoading = ref.watch(productProvider).isLoadingDiscounted;
                  
                  return ProductSection(
                    title: '💸 특가 할인',
                    subtitle: '놓치면 후회할 할인 상품',
                    products: discountedProducts,
                    isLoading: isLoading,
                    onViewAll: () => _navigateToSearch(context, '할인상품'),
                    showDiscountOnly: true,
                  );
                },
              ),
              
              const SizedBox(height: 80), // 하단 네비게이션 여백
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addTestProduct(),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('테스트 상품 추가'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }
  
  void _addTestProduct() async {
    // 테스트용 샘플 상품 생성
    final testProduct = Product(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      displayName: '테스트 상품 ${DateTime.now().millisecond}',
      description: '이것은 장바구니 기능을 테스트하기 위한 샘플 상품입니다.',
      categoryCode: 'TEST',
      brand: '테스트 브랜드',
      prices: ProductPrices(
        id: 'test_price_${DateTime.now().millisecond}',
        productId: DateTime.now().millisecondsSinceEpoch.toString(),
        originalPrice: 29900,
        salePrice: 24900,
        discountRate: 17,
        flexzonePrice: 22900,
      ),
      tags: ['테스트', '장바구니', '샘플'],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      saleStatus: 'ON_SALE',
      displayStatus: 'DISPLAYED',
    );
    
    try {
      await ref.read(cartProvider.notifier).addToCart(
        product: testProduct,
        quantity: 1,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('테스트 상품이 장바구니에 추가되었습니다!'),
            backgroundColor: AppTheme.primaryColor,
            action: SnackBarAction(
              label: '장바구니 보기',
              textColor: Colors.white,
              onPressed: () => context.push('/cart'),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('장바구니 추가에 실패했습니다: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.surfaceColor,
      elevation: 0,
      scrolledUnderElevation: 1,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      title: Row(
        children: [
          // 프리미엄 로고 디자인
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.storefront_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppConstants.appName,
                style: AppTheme.headlineSmall.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '프리미엄 쇼핑몰',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textTertiary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        // 검색 버튼 
        Container(
          margin: const EdgeInsets.only(right: 4),
          child: IconButton(
            onPressed: () => context.push('/search'),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.dividerColor,
                  width: 0.5,
                ),
              ),
              child: Icon(
                Icons.search_outlined,
                color: AppTheme.textSecondary,
                size: 20,
              ),
            ),
          ),
        ),
        
        // 장바구니 버튼 - 프리미엄 디자인
        Container(
          margin: const EdgeInsets.only(right: 4),
          child: Consumer(
            builder: (context, ref, child) {
              final cartItemCount = ref.watch(cartItemCountProvider);
              
              return IconButton(
                onPressed: () => context.push('/cart'),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.dividerColor,
                          width: 0.5,
                        ),
                      ),
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        color: AppTheme.textSecondary,
                        size: 20,
                      ),
                    ),
                    if (cartItemCount > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppTheme.saleColor, AppTheme.discountColor],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.saleColor.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            cartItemCount > 99 ? '99+' : '$cartItemCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              height: 1.0,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        
        // 알림 버튼 - 프리미엄 디자인
        Container(
          margin: const EdgeInsets.only(right: 16),
          child: IconButton(
            onPressed: () => context.push('/notifications'),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.dividerColor,
                      width: 0.5,
                    ),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                ),
                // 알림 뱃지 (데모용)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppTheme.saleColor,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.saleColor.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppConstants.defaultPadding,
        AppConstants.smallPadding,
        AppConstants.defaultPadding,
        AppConstants.defaultPadding,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.dividerColor,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowColor.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.02),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => context.push('/search'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.search_outlined,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '상품명, 브랜드명을 검색해보세요',
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.textTertiary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '💡 AI 추천 검색어: "맨투맨", "향수", "가방"',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textLight,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor.withValues(alpha: 0.1),
                      AppTheme.secondaryColor.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.primaryColor.withValues(alpha: 0.15),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.mic_outlined,
                        size: 14,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '음성',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToSearch(BuildContext context, String category) {
    context.push('/search?category=$category');
  }
}

