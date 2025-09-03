import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

class HomeCategoryGrid extends StatelessWidget {
  const HomeCategoryGrid({super.key});

  // 샘플 카테고리 데이터
  static const List<CategoryData> _categories = [
    CategoryData(
      id: 'fashion',
      name: '패션·뷰티',
      icon: Icons.checkroom_outlined,
      color: AppTheme.primaryColor,
    ),
    CategoryData(
      id: 'electronics',
      name: '디지털·가전',
      icon: Icons.smartphone_outlined,
      color: AppTheme.secondaryColor,
    ),
    CategoryData(
      id: 'home',
      name: '홈·리빙',
      icon: Icons.home_outlined,
      color: AppTheme.accentColor,
    ),
    CategoryData(
      id: 'sports',
      name: '스포츠·레저',
      icon: Icons.sports_soccer_outlined,
      color: AppTheme.successColor,
    ),
    CategoryData(
      id: 'food',
      name: '식품·생필품',
      icon: Icons.local_grocery_store_outlined,
      color: AppTheme.discountColor,
    ),
    CategoryData(
      id: 'books',
      name: '도서·문구',
      icon: Icons.menu_book_outlined,
      color: AppTheme.premiumColor,
    ),
    CategoryData(
      id: 'kids',
      name: '유아·완구',
      icon: Icons.toys_outlined,
      color: AppTheme.newColor,
    ),
    CategoryData(
      id: 'more',
      name: '전체보기',
      icon: Icons.apps_outlined,
      color: AppTheme.textSecondary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: 8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              '🗂️ 카테고리',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          
          // 카테고리 그리드
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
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
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 16,
                mainAxisSpacing: 20,
                childAspectRatio: 1,
              ),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                return _buildCategoryItem(context, _categories[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(BuildContext context, CategoryData category) {
    return GestureDetector(
      onTap: () => _onCategoryTap(context, category),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 카테고리 아이콘
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: category.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              category.icon,
              size: 24,
              color: category.color,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // 카테고리 이름
          Flexible(
            child: Text(
              category.name,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _onCategoryTap(BuildContext context, CategoryData category) {
    if (category.id == 'more') {
      // 전체 카테고리 검색 페이지로 이동
      context.push('/category-search');
    } else {
      // 해당 카테고리 상품 목록 페이지로 이동
      context.push('/search?category=${category.id}');
    }
  }
}

class CategoryData {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const CategoryData({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}