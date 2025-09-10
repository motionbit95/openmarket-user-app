import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/providers/product_provider.dart';

class SearchFilterBar extends ConsumerStatefulWidget {
  const SearchFilterBar({super.key});

  @override
  ConsumerState<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends ConsumerState<SearchFilterBar> {
  
  final List<FilterOption> _sortOptions = [
    FilterOption(value: 'latest', label: '최신순'),
    FilterOption(value: 'popularity', label: '인기순'),
    FilterOption(value: 'price_asc', label: '낮은가격순'),
    FilterOption(value: 'price_desc', label: '높은가격순'),
    FilterOption(value: 'rating', label: '평점순'),
  ];

  // 필터 상태
  double _minRating = 0.0;
  RangeValues _priceRange = const RangeValues(0, 1000000);
  String? _selectedBrand;

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchStateProvider);
    final selectedSort = searchState.sortBy;
    
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: Row(
        children: [
          // 정렬 필터
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _sortOptions.map((option) {
                  final isSelected = selectedSort == option.value;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        option.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected 
                              ? Theme.of(context).primaryColor 
                              : AppTheme.textSecondary,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          _onSortChanged(option.value);
                        }
                      },
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      side: BorderSide(
                        color: isSelected 
                            ? Theme.of(context).primaryColor
                            : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      ),
                      checkmarkColor: Theme.of(context).primaryColor,
                      showCheckmark: false,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          
          // 필터 버튼
          Container(
            width: 1,
            height: 24,
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),
          
          InkWell(
            onTap: _showFilterBottomSheet,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.filter_list,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '필터',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onSortChanged(String sortValue) {
    ref.read(searchStateProvider.notifier).changeSort(sortValue);
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SearchFilterBottomSheet(),
    );
  }
}

class FilterOption {
  final String value;
  final String label;

  const FilterOption({
    required this.value,
    required this.label,
  });
}

class SearchFilterBottomSheet extends ConsumerStatefulWidget {
  const SearchFilterBottomSheet({super.key});

  @override
  ConsumerState<SearchFilterBottomSheet> createState() => _SearchFilterBottomSheetState();
}

class _SearchFilterBottomSheetState extends ConsumerState<SearchFilterBottomSheet> {
  RangeValues _priceRange = const RangeValues(0, 1000000);
  String? _selectedBrand;
  double? _minRating;
  bool _freeShippingOnly = false;
  bool _discountOnly = false;

  final List<String> _brands = [
    '나이키', '아디다스', '삼성', 'LG', '애플', '소니', '무인양품', 'IKEA'
  ];

  @override
  void initState() {
    super.initState();
    // 현재 검색 상태에서 필터 값들을 가져와서 초기화
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final searchState = ref.read(searchStateProvider);
      setState(() {
        if (searchState.minPrice != null || searchState.maxPrice != null) {
          _priceRange = RangeValues(
            searchState.minPrice ?? 0,
            searchState.maxPrice ?? 1000000,
          );
        }
        _selectedBrand = searchState.currentBrand;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 헤더
          Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '검색 필터',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: _resetFilters,
                      child: Text(
                        '초기화',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // 필터 옵션들
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 가격 범위
                  _buildPriceRangeSection(),
                  
                  const SizedBox(height: 24),
                  
                  // 브랜드
                  _buildBrandSection(),
                  
                  const SizedBox(height: 24),
                  
                  // 평점
                  _buildRatingSection(),
                  
                  const SizedBox(height: 24),
                  
                  // 기타 옵션
                  _buildOtherOptionsSection(),
                ],
              ),
            ),
          ),
          
          // 적용 버튼
          Container(
            padding: EdgeInsets.only(
              left: AppConstants.defaultPadding,
              right: AppConstants.defaultPadding,
              bottom: AppConstants.defaultPadding + MediaQuery.of(context).padding.bottom,
              top: AppConstants.defaultPadding,
            ),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
                ),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _applyFilters,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  '필터 적용',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRangeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '가격 범위',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        RangeSlider(
          values: _priceRange,
          min: 0,
          max: 1000000,
          divisions: 20,
          labels: RangeLabels(
            '${_priceRange.start.round().toString()}원',
            '${_priceRange.end.round().toString()}원',
          ),
          onChanged: (values) {
            setState(() {
              _priceRange = values;
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_priceRange.start.round().toString()}원',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              '${_priceRange.end.round().toString()}원',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBrandSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '브랜드',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _brands.map((brand) {
            final isSelected = _selectedBrand == brand;
            return FilterChip(
              label: Text(brand),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedBrand = selected ? brand : null;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRatingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '최소 평점',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: List.generate(5, (index) {
            final rating = index + 1.0;
            final isSelected = _minRating == rating;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star,
                      size: 16,
                      color: isSelected 
                          ? Theme.of(context).primaryColor 
                          : AppTheme.accentColor,
                    ),
                    const SizedBox(width: 4),
                    Text('$rating'),
                  ],
                ),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _minRating = selected ? rating : null;
                  });
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildOtherOptionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '기타 옵션',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          value: _freeShippingOnly,
          onChanged: (value) {
            setState(() {
              _freeShippingOnly = value ?? false;
            });
          },
          title: const Text('무료배송만'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        CheckboxListTile(
          value: _discountOnly,
          onChanged: (value) {
            setState(() {
              _discountOnly = value ?? false;
            });
          },
          title: const Text('할인상품만'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ],
    );
  }

  void _resetFilters() {
    setState(() {
      _priceRange = const RangeValues(0, 1000000);
      _selectedBrand = null;
      _minRating = null;
      _freeShippingOnly = false;
      _discountOnly = false;
    });
  }

  void _applyFilters() {
    // 모든 필터 옵션을 API에 전달
    ref.read(searchStateProvider.notifier).applyFilters(
      brand: _selectedBrand,
      minPrice: _priceRange.start,
      maxPrice: _priceRange.end,
      minRating: _minRating,
      freeShippingOnly: _freeShippingOnly,
      discountOnly: _discountOnly,
    );
    
    Navigator.of(context).pop();
  }
}