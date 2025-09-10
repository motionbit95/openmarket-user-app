import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/models/category_model.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/responsive_layout.dart';

class CategorySearchPage extends ConsumerStatefulWidget {
  final String? selectedCategory;

  const CategorySearchPage({super.key, this.selectedCategory});

  @override
  ConsumerState<CategorySearchPage> createState() => _CategorySearchPageState();
}

class _CategorySearchPageState extends ConsumerState<CategorySearchPage> {
  String? _selectedMainCategoryId;
  String? _selectedSubCategoryId;
  final ScrollController _mainScrollController = ScrollController();
  final ScrollController _subScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // 홈에서 선택된 카테고리가 있으면 해당 카테고리를 미리 선택
    if (widget.selectedCategory != null) {
      // 선택된 카테고리에 맞는 메인 카테고리를 찾아서 설정
      _selectedSubCategoryId = widget.selectedCategory;
      // 필요시 메인 카테고리도 설정할 수 있음
    }
  }

  @override
  void dispose() {
    _mainScrollController.dispose();
    _subScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mainCategories = CategoryData.getMainCategories();
    final selectedMainCategory = _selectedMainCategoryId != null
        ? CategoryData.findCategoryById(_selectedMainCategoryId!)
        : null;
    final subCategories = _selectedMainCategoryId != null
        ? CategoryData.getSubCategories(_selectedMainCategoryId!)
        : <Category>[];

    return ResponsiveScaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(
        title: '카테고리',
        showBackButton: true,
        onBackPressed: () => context.pop(),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_outlined),
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 헤더 정보
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: AppTheme.surfaceColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '카테고리별 상품 찾기',
                    style: AppTheme.headlineSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '메인 카테고리를 선택 후 세부 카테고리를 선택하세요',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // 선택된 카테고리 표시
            if (_selectedMainCategoryId != null ||
                _selectedSubCategoryId != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.05),
                  border: Border(
                    bottom: BorderSide(
                      color: AppTheme.dividerColor,
                      width: 0.5,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppTheme.primaryColor,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _buildBreadcrumb(),
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (_selectedSubCategoryId != null)
                      TextButton(
                        onPressed: () => _navigateToProducts(),
                        style: TextButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(80, 32),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          '상품보기',
                          style: AppTheme.bodySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

            // 두 패널 레이아웃
            Expanded(
              child: Row(
                children: [
                  // 메인 카테고리 패널 (왼쪽)
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor,
                        border: Border(
                          right: BorderSide(
                            color: AppTheme.dividerColor,
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 3,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '메인 카테고리',
                                  style: AppTheme.titleMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Scrollbar(
                              controller: _mainScrollController,
                              child: ListView.builder(
                                controller: _mainScrollController,
                                padding: EdgeInsets.zero,
                                itemCount: mainCategories.length,
                                itemBuilder: (context, index) {
                                  final category = mainCategories[index];
                                  final isSelected =
                                      _selectedMainCategoryId == category.id;

                                  return _buildMainCategoryItem(
                                    category,
                                    isSelected,
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 서브 카테고리 패널 (오른쪽)
                  Expanded(
                    flex: 3,
                    child: Container(
                      color: AppTheme.backgroundColor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 3,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentColor,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  selectedMainCategory?.name ?? '세부 카테고리',
                                  style: AppTheme.titleMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: _selectedMainCategoryId == null
                                ? _buildEmptySubCategoryState()
                                : Scrollbar(
                                    controller: _subScrollController,
                                    child: ListView.builder(
                                      controller: _subScrollController,
                                      padding: EdgeInsets.zero,
                                      itemCount: subCategories.length,
                                      itemBuilder: (context, index) {
                                        final category = subCategories[index];
                                        final isSelected =
                                            _selectedSubCategoryId ==
                                            category.id;

                                        return _buildSubCategoryItem(
                                          category,
                                          isSelected,
                                        );
                                      },
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainCategoryItem(Category category, bool isSelected) {
    return Material(
      color: isSelected
          ? AppTheme.primaryColor.withValues(alpha: 0.1)
          : Colors.transparent,
      child: InkWell(
        onTap: () => _onMainCategorySelected(category),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryColor.withValues(alpha: 0.15)
                      : AppTheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getCategoryIcon(category.iconName),
                  color: isSelected
                      ? AppTheme.primaryColor
                      : AppTheme.textSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category.name,
                  style: AppTheme.bodyMedium.copyWith(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : AppTheme.textPrimary,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: isSelected ? AppTheme.primaryColor : AppTheme.textLight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubCategoryItem(Category category, bool isSelected) {
    return Material(
      color: isSelected
          ? AppTheme.accentColor.withValues(alpha: 0.1)
          : Colors.transparent,
      child: InkWell(
        onTap: () => _onSubCategorySelected(category),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isSelected ? AppTheme.accentColor : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.accentColor : AppTheme.textLight,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category.name,
                  style: AppTheme.bodyMedium.copyWith(
                    color: isSelected
                        ? AppTheme.accentColor
                        : AppTheme.textPrimary,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check, size: 16, color: AppTheme.accentColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySubCategoryState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(
                Icons.category_outlined,
                size: 40,
                color: AppTheme.textLight,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '메인 카테고리를 선택하세요',
              style: AppTheme.titleMedium.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '왼쪽 패널에서 메인 카테고리를\n선택하면 세부 카테고리가 표시됩니다',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textLight,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _onMainCategorySelected(Category category) {
    setState(() {
      if (_selectedMainCategoryId == category.id) {
        // 이미 선택된 카테고리를 다시 클릭하면 선택 해제
        _selectedMainCategoryId = null;
        _selectedSubCategoryId = null;
      } else {
        _selectedMainCategoryId = category.id;
        _selectedSubCategoryId = null; // 서브 카테고리 선택 초기화
      }
    });

    // 서브 카테고리 스크롤을 맨 위로
    if (_subScrollController.hasClients) {
      _subScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _onSubCategorySelected(Category category) {
    setState(() {
      _selectedSubCategoryId = _selectedSubCategoryId == category.id
          ? null
          : category.id;
    });
  }

  String _buildBreadcrumb() {
    final mainCategory = CategoryData.findCategoryById(
      _selectedMainCategoryId!,
    );
    if (_selectedSubCategoryId != null) {
      final subCategory = CategoryData.findCategoryById(
        _selectedSubCategoryId!,
      );
      return '${mainCategory?.name} > ${subCategory?.name}';
    } else {
      return '${mainCategory?.name}';
    }
  }

  void _navigateToProducts() {
    if (_selectedSubCategoryId != null) {
      context.push('/search?category=$_selectedSubCategoryId');
    } else if (_selectedMainCategoryId != null) {
      context.push('/search?category=$_selectedMainCategoryId');
    }
  }

  IconData _getCategoryIcon(String? iconName) {
    if (iconName == null) return Icons.category;

    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'child_care':
        return Icons.child_care;
      case 'kitchen':
        return Icons.kitchen;
      case 'checkroom':
        return Icons.checkroom;
      case 'home':
        return Icons.home;
      case 'spa':
        return Icons.spa;
      case 'medical_services':
        return Icons.medical_services;
      case 'pets':
        return Icons.pets;
      case 'living':
        return Icons.living;
      case 'sports':
        return Icons.sports_soccer;
      case 'devices':
        return Icons.devices;
      case 'directions_car':
        return Icons.directions_car;
      case 'music_note':
        return Icons.music_note;
      case 'menu_book':
        return Icons.menu_book;
      default:
        return Icons.category;
    }
  }
}
