import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/providers/product_provider.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../features/profile/providers/recently_viewed_provider.dart'
    as recently_viewed;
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

              // 최근 본 상품
              Consumer(
                builder: (context, ref, child) {
                  final authState = ref.watch(authProvider);

                  // 로그인하지 않은 경우 빈 상품 목록으로 즉시 렌더링
                  if (!authState.isLoggedIn) {
                    return ProductSection(
                      title: '👀 최근 본 상품',
                      subtitle: '로그인 후 상품 조회 기록을 확인하세요',
                      products: const [],
                      isLoading: false,
                      showViewAllButton: false,
                    );
                  }

                  // 로그인한 사용자만 provider 사용
                  final recentlyViewedAsync = ref.watch(
                    recently_viewed.recentlyViewedNotifierProvider,
                  );

                  return recentlyViewedAsync.when(
                    data: (products) {
                      return ProductSection(
                        title: '👀 최근 본 상품',
                        subtitle: products.isEmpty
                            ? '상품을 둘러보고 기록을 만들어보세요'
                            : '다시 보고 싶은 상품들',
                        products: products.take(10).toList(),
                        isLoading: false,
                        onViewAll: products.isNotEmpty
                            ? () => context.push('/profile/recently-viewed')
                            : null,
                        showViewAllButton: products.length > 4,
                      );
                    },
                    loading: () => ProductSection(
                      title: '👀 최근 본 상품',
                      subtitle: '불러오는 중...',
                      products: const [],
                      isLoading: true,
                      showViewAllButton: false,
                    ),
                    error: (_, __) => ProductSection(
                      title: '👀 최근 본 상품',
                      subtitle: '상품을 둘러보고 기록을 만들어보세요',
                      products: const [],
                      isLoading: false,
                      showViewAllButton: false,
                    ),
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
                  final discountedProducts = ref.watch(
                    discountedProductsProvider,
                  );
                  final isLoading = ref
                      .watch(productProvider)
                      .isLoadingDiscounted;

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
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.surfaceColor,
      elevation: 0,
      scrolledUnderElevation: 1,
      surfaceTintColor: Colors.transparent,
      centerTitle: false, // 로고를 왼쪽에 두기 위해 false로 변경
      title: Container(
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
        child: Icon(Icons.storefront_outlined, color: Colors.white, size: 24),
      ),
      actions: [
        // 장바구니 버튼만 보이게
        Consumer(
          builder: (context, ref, child) {
            final cartItemCount = ref.watch(cartItemCountProvider);

            return IconButton(
              onPressed: () => context.push('/cart'),
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    color: AppTheme.textSecondary,
                    size: 24,
                  ),
                  if (cartItemCount > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.saleColor,
                              AppTheme.discountColor,
                            ],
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
        const SizedBox(width: 8),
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
      child: InkWell(
        onTap: () => context.push('/search'),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.dividerColor, width: 0.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.search, color: AppTheme.textTertiary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '상품명, 브랜드명을 검색해보세요',
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.textTertiary,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
