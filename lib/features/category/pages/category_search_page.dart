import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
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
  String? _selectedMainCategoryCode;
  String? _selectedSubCategoryCode;
  final ScrollController _mainScrollController = ScrollController();
  final ScrollController _subScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // 홈에서 선택된 카테고리가 있으면 해당 카테고리를 미리 선택
    if (widget.selectedCategory != null) {
      _selectedSubCategoryCode = widget.selectedCategory;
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
    final subCategories = _selectedMainCategoryCode != null
        ? CategoryData.getSubCategories(_selectedMainCategoryCode!)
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
            // 선택된 카테고리 표시 UI 제거됨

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
                                      _selectedMainCategoryCode ==
                                      category.code;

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
                          Expanded(
                            child: _selectedMainCategoryCode == null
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
                                            _selectedSubCategoryCode ==
                                            category.code;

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
        onTap: () => _onSubCategorySelectedAndNavigate(category),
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
              '메인 카테고리를\n선택하세요',
              style: AppTheme.titleMedium.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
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
      if (_selectedMainCategoryCode == category.code) {
        // 이미 선택된 카테고리를 다시 클릭하면 선택 해제
        _selectedMainCategoryCode = null;
        _selectedSubCategoryCode = null;
      } else {
        _selectedMainCategoryCode = category.code;
        _selectedSubCategoryCode = null; // 서브 카테고리 선택 초기화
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

  // 세부 카테고리 선택 시 바로 이동
  void _onSubCategorySelectedAndNavigate(Category category) {
    setState(() {
      _selectedSubCategoryCode = category.code;
    });
    context.push('/search?category=${category.code}');
  }
}
