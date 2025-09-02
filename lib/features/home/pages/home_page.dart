import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/providers/product_provider.dart';
import '../../../features/cart/providers/cart_provider.dart';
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
    return Scaffold(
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
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.backgroundColor,
      elevation: 0,
      title: Row(
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            color: Theme.of(context).primaryColor,
            size: 28,
          ),
          const SizedBox(width: 8),
          Text(
            AppConstants.appName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
      actions: [
        // 장바구니 버튼
        Consumer(
          builder: (context, ref, child) {
            final cartItemCount = ref.watch(cartItemCountProvider);
            
            return IconButton(
              onPressed: () => context.push('/cart'),
              icon: Stack(
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  if (cartItemCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          cartItemCount > 99 ? '99+' : '$cartItemCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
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
        
        // 알림 버튼
        IconButton(
          onPressed: () => context.push('/notifications'),
          icon: Stack(
            children: [
              Icon(
                Icons.notifications_outlined,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              // 알림 뱃지 (추후 구현)
              // Positioned(
              //   right: 0,
              //   top: 0,
              //   child: Container(
              //     padding: const EdgeInsets.all(2),
              //     decoration: BoxDecoration(
              //       color: Theme.of(context).primaryColor,
              //       borderRadius: BorderRadius.circular(6),
              //     ),
              //     constraints: const BoxConstraints(
              //       minWidth: 12,
              //       minHeight: 12,
              //     ),
              //     child: const Text(
              //       '3',
              //       style: TextStyle(
              //         color: Colors.white,
              //         fontSize: 8,
              //       ),
              //       textAlign: TextAlign.center,
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => context.push('/search'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          child: Row(
            children: [
              Icon(
                Icons.search,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '상품명, 브랜드명을 검색해보세요',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.mic_none,
                      size: 16,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '음성검색',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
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

