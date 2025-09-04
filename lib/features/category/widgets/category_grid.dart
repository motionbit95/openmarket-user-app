import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

class CategoryGrid extends StatefulWidget {
  final String? selectedCategory;
  
  const CategoryGrid({
    super.key,
    this.selectedCategory,
  });

  @override
  State<CategoryGrid> createState() => _CategoryGridState();
}

class _CategoryGridState extends State<CategoryGrid> {
  String? _selectedCategoryId;

  static const List<CategoryData> _categories = [
    CategoryData(
      id: 'C-FASHION-SHOES',
      name: '신발',
      icon: Icons.checkroom_outlined,
      color: AppTheme.primaryColor,
      description: '운동화, 구두, 부츠',
    ),
    CategoryData(
      id: 'C-DIGITAL-PHONE',
      name: '휴대폰·태블릿',
      icon: Icons.smartphone_outlined,
      color: AppTheme.secondaryColor,
      description: '스마트폰, 태블릿, 액세서리',
    ),
    CategoryData(
      id: 'C-HOME-KITCHEN',
      name: '주방용품',
      icon: Icons.kitchen_outlined,
      color: AppTheme.accentColor,
      description: '냄비, 프라이팬, 주방도구',
    ),
    CategoryData(
      id: 'C-BEAUTY-SKINCARE',
      name: '스킨케어',
      icon: Icons.face_outlined,
      color: AppTheme.successColor,
      description: '세럼, 토너, 크림',
    ),
    CategoryData(
      id: 'C-SPORTS-FITNESS',
      name: '스포츠·피트니스',
      icon: Icons.sports_soccer_outlined,
      color: AppTheme.discountColor,
      description: '운동기구, 헬스복',
    ),
    CategoryData(
      id: 'C-FOOD-MEAT-EGG',
      name: '축산·계란',
      icon: Icons.local_grocery_store_outlined,
      color: AppTheme.premiumColor,
      description: '소고기, 닭고기, 계란',
    ),
    CategoryData(
      id: 'C-PET-DOG',
      name: '강아지용품',
      icon: Icons.pets_outlined,
      color: AppTheme.newColor,
      description: '사료, 장난감, 의류',
    ),
  ];

  @override
  void initState() {
    super.initState();
    // 홈에서 선택된 카테고리가 있으면 설정
    _selectedCategoryId = widget.selectedCategory;
    
    // 선택된 카테고리가 있으면 바로 검색 페이지로 이동
    if (_selectedCategoryId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.push('/search?category=$_selectedCategoryId');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 헤더 텍스트
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Text(
              '🗂️ 모든 카테고리',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          
          // 카테고리 그리드
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              return _buildCategoryItem(_categories[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(CategoryData category) {
    return GestureDetector(
      onTap: () => context.push('/search?category=${category.id}'),
      child: Container(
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
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 아이콘 컨테이너
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  category.icon,
                  size: 30,
                  color: category.color,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // 카테고리 이름
              Text(
                category.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 4),
              
              // 설명
              Text(
                category.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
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