import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

class CategoryGrid extends StatelessWidget {
  const CategoryGrid({super.key});

  static const List<CategoryData> _categories = [
    CategoryData(
      id: 'fashion',
      name: '패션·뷰티',
      icon: Icons.checkroom_outlined,
      color: AppTheme.primaryColor,
      description: '의류, 신발, 화장품',
    ),
    CategoryData(
      id: 'electronics',
      name: '디지털·가전',
      icon: Icons.smartphone_outlined,
      color: AppTheme.secondaryColor,
      description: '스마트폰, 컴퓨터, 가전',
    ),
    CategoryData(
      id: 'home',
      name: '홈·리빙',
      icon: Icons.home_outlined,
      color: AppTheme.accentColor,
      description: '가구, 인테리어, 주방',
    ),
    CategoryData(
      id: 'sports',
      name: '스포츠·레저',
      icon: Icons.sports_soccer_outlined,
      color: AppTheme.successColor,
      description: '운동용품, 아웃도어',
    ),
    CategoryData(
      id: 'food',
      name: '식품·생필품',
      icon: Icons.local_grocery_store_outlined,
      color: AppTheme.discountColor,
      description: '식품, 생활용품',
    ),
    CategoryData(
      id: 'books',
      name: '도서·문구',
      icon: Icons.menu_book_outlined,
      color: AppTheme.premiumColor,
      description: '책, 문구용품',
    ),
    CategoryData(
      id: 'kids',
      name: '유아·완구',
      icon: Icons.toys_outlined,
      color: AppTheme.newColor,
      description: '유아용품, 장난감',
    ),
    CategoryData(
      id: 'health',
      name: '건강·의료',
      icon: Icons.health_and_safety_outlined,
      color: AppTheme.infoColor,
      description: '건강식품, 의료기기',
    ),
    CategoryData(
      id: 'pet',
      name: '반려동물',
      icon: Icons.pets_outlined,
      color: AppTheme.warningColor,
      description: '사료, 용품',
    ),
    CategoryData(
      id: 'car',
      name: '자동차·용품',
      icon: Icons.directions_car_outlined,
      color: AppTheme.darkColor,
      description: '자동차 용품, 부품',
    ),
    CategoryData(
      id: 'gift',
      name: '선물·꽃',
      icon: Icons.card_giftcard_outlined,
      color: AppTheme.saleColor,
      description: '선물, 꽃, 기념품',
    ),
    CategoryData(
      id: 'more',
      name: '전체보기',
      icon: Icons.apps_outlined,
      color: AppTheme.textSecondary,
      description: '모든 카테고리',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 헤더
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Row(
              children: [
                Text(
                  '전체 카테고리',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_categories.length - 1}개',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 카테고리 그리드
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              return _buildCategoryCard(context, _categories[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, CategoryData category) {
    return GestureDetector(
      onTap: () => _onCategoryTap(context, category),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // 카테고리 아이콘
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    category.icon,
                    size: 24,
                    color: category.color,
                  ),
                ),
                
                const Spacer(),
                
                // 화살표 아이콘
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // 카테고리 이름
            Text(
              category.name,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: 4),
            
            // 카테고리 설명
            Text(
              category.description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _onCategoryTap(BuildContext context, CategoryData category) {
    if (category.id == 'more') {
      // 전체 카테고리는 검색 페이지로
      context.push('/search');
    } else {
      // 특정 카테고리 상품 검색
      context.push('/search?category=${category.id}');
    }
  }
}

class CategoryData {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final String description;

  const CategoryData({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
  });
}