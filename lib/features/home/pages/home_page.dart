import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Navigate to search
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              // Navigate to cart
            },
          ),
        ],
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 개인화 추천 섹션
            _RecommendationSection(
              title: '당신을 위한 추천',
              subtitle: '취향에 맞는 상품을 골라봤어요',
            ),
            
            SizedBox(height: AppConstants.largePadding),
            
            // 인기 상품 섹션
            _RecommendationSection(
              title: '지금 인기있는 상품',
              subtitle: '많은 사람들이 선택한 상품',
            ),
            
            SizedBox(height: AppConstants.largePadding),
            
            // 카테고리별 추천
            _CategorySection(),
            
            SizedBox(height: AppConstants.largePadding),
            
            // 최근 본 상품
            _RecentlyViewedSection(),
          ],
        ),
      ),
    );
  }
}

class _RecommendationSection extends StatelessWidget {
  final String title;
  final String subtitle;
  
  const _RecommendationSection({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () {
                // Navigate to see more
              },
              child: const Text('더보기'),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Placeholder for product grid
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: const Center(
            child: Text('상품 목록 (구현 예정)'),
          ),
        ),
      ],
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '카테고리별 둘러보기',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Placeholder for category grid
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: const Center(
            child: Text('카테고리 그리드 (구현 예정)'),
          ),
        ),
      ],
    );
  }
}

class _RecentlyViewedSection extends StatelessWidget {
  const _RecentlyViewedSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '최근 본 상품',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            TextButton(
              onPressed: () {
                // Navigate to recently viewed
              },
              child: const Text('전체보기'),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Placeholder for recently viewed products
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: const Center(
            child: Text('최근 본 상품 리스트 (구현 예정)'),
          ),
        ),
      ],
    );
  }
}