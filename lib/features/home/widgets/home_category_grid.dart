import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

class HomeCategoryGrid extends StatelessWidget {
  const HomeCategoryGrid({super.key});

  // 실제 백엔드에 존재하는 카테고리들로 매핑
  static const List<CategoryData> _categories = [
    CategoryData(
      id: 'C-FASHION-SHOES',
      name: '신발',
      icon: Icons.checkroom_outlined,
      color: AppTheme.primaryColor,
    ),
    CategoryData(
      id: 'C-DIGITAL-PHONE',
      name: '휴대폰·태블릿',
      icon: Icons.smartphone_outlined,
      color: AppTheme.secondaryColor,
    ),
    CategoryData(
      id: 'C-HOME-KITCHEN',
      name: '주방용품',
      icon: Icons.kitchen_outlined,
      color: AppTheme.accentColor,
    ),
    CategoryData(
      id: 'C-BEAUTY-SKINCARE',
      name: '스킨케어',
      icon: Icons.face_outlined,
      color: AppTheme.premiumColor,
    ),
    CategoryData(
      id: 'C-SPORTS-FITNESS',
      name: '스포츠·피트니스',
      icon: Icons.sports_soccer_outlined,
      color: AppTheme.successColor,
    ),
    CategoryData(
      id: 'C-FOOD-MEAT-EGG',
      name: '축산·계란',
      icon: Icons.local_grocery_store_outlined,
      color: AppTheme.discountColor,
    ),
    CategoryData(
      id: 'C-PET-DOG',
      name: '강아지용품',
      icon: Icons.pets_outlined,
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
      // bottom navigation의 카테고리 탭으로 이동
      context.go('/category');
    } else {
      // 선택한 카테고리 정보와 함께 카테고리 탭으로 이동
      context.go('/category?selectedCategory=${category.id}');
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