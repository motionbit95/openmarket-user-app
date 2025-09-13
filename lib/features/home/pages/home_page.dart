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
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(productProvider.notifier).loadHomeProducts();
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 상단 프로모션 배너 (심플하게)
              _buildPromoBanner(context),

              // 카테고리 그리드
              const HomeCategoryGrid(),

              const SizedBox(height: 16),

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

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.white,
      centerTitle: false,
      title: Text(
        'OpenMarket',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => context.push('/search'),
          icon: Icon(
            Icons.search,
            color: Colors.black54,
            size: 24,
          ),
        ),
        Consumer(
          builder: (context, ref, child) {
            final cartItemCount = ref.watch(cartItemCountProvider);

            return IconButton(
              onPressed: () => context.push('/cart'),
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.black54,
                    size: 24,
                  ),
                  if (cartItemCount > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          cartItemCount > 99 ? '99+' : '$cartItemCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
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
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildPromoBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '신규 가입 혜택',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '첫 구매 시 15% 할인쿠폰',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '받기',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToSearch(BuildContext context, String category) {
    context.push('/search?category=$category');
  }
}
