import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/providers/product_provider.dart';
import '../../../shared/widgets/product_card.dart';
import '../../../shared/widgets/responsive_layout.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/search_filter_bar.dart';
import '../widgets/search_suggestions.dart';

class SearchPage extends ConsumerStatefulWidget {
  final String? initialQuery;
  final String? category;

  const SearchPage({
    super.key,
    this.initialQuery,
    this.category,
  });

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late TextEditingController _searchController;
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
    
    // 카테고리가 있으면 자동으로 검색 실행
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.category != null || widget.initialQuery != null) {
        _performSearch();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchStateProvider);
    
    return ResponsiveScaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: SearchBarWidget(
          controller: _searchController,
          focusNode: _searchFocusNode,
          onSubmitted: (query) {
            if (query.isNotEmpty) {
              _performSearch();
            }
          },
          onChanged: (query) {
            setState(() {
              _isSearching = query.isNotEmpty && _searchFocusNode.hasFocus;
            });
          },
        ),
      ),
      body: Column(
        children: [
          // 필터 바
          if (!_isSearching && searchState.searchResults.isNotEmpty)
            const SearchFilterBar(),
          
          // 메인 콘텐츠
          Expanded(
            child: _isSearching 
                ? SearchSuggestions(
                    query: _searchController.text,
                    onSuggestionTap: (suggestion) {
                      _searchController.text = suggestion;
                      _searchFocusNode.unfocus();
                      _performSearch();
                    },
                  )
                : _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    final searchState = ref.watch(searchStateProvider);
    
    if (searchState.isLoading && searchState.searchResults.isEmpty) {
      return _buildLoadingState();
    }
    
    if (searchState.error != null && searchState.searchResults.isEmpty) {
      return _buildErrorState(searchState.error!);
    }
    
    if (searchState.searchResults.isEmpty && !searchState.isLoading) {
      return _buildEmptyState();
    }
    
    return _buildProductGrid(searchState.searchResults, searchState.isLoading);
  }

  Widget _buildProductGrid(List<Product> products, bool isLoading) {
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        // 무한 스크롤 로직
        if (!isLoading && 
            scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          ref.read(searchStateProvider.notifier).loadMore();
        }
        return true;
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 검색 결과 헤더
            _buildSearchHeader(products.length),
            
            const SizedBox(height: 16),
            
            // 상품 그리드
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 12,
                mainAxisSpacing: 16,
              ),
              itemCount: products.length + (isLoading ? 2 : 0),
              itemBuilder: (context, index) {
                if (index >= products.length) {
                  return _buildLoadingCard();
                }
                
                return GridProductCard(
                  product: products[index],
                );
              },
            ),
            
            // 로딩 인디케이터 (더 로드할 때)
            if (isLoading && products.isNotEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader(int resultCount) {
    final searchState = ref.watch(searchStateProvider);
    String headerText = '';
    
    if (widget.category != null) {
      headerText = '카테고리: ${_getCategoryName(widget.category!)}';
    } else if (searchState.currentQuery != null) {
      headerText = "'${searchState.currentQuery}' 검색결과";
    }
    
    return Row(
      children: [
        Expanded(
          child: Text(
            headerText,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '$resultCount개',
            style: TextStyle(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return GridView.builder(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => _buildLoadingCard(),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 12,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 10,
                    width: 80,
                    color: Colors.grey[300],
                  ),
                  const Spacer(),
                  Container(
                    height: 16,
                    width: 100,
                    color: Colors.grey[300],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: AppTheme.textLight,
          ),
          const SizedBox(height: 16),
          Text(
            '검색 결과가 없습니다',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '다른 검색어로 시도해보세요',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textLight,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              _searchController.clear();
              _searchFocusNode.requestFocus();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('다시 검색'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            '검색 중 오류가 발생했습니다',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _performSearch,
            icon: const Icon(Icons.refresh),
            label: const Text('다시 시도'),
          ),
        ],
      ),
    );
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isEmpty && widget.category == null) return;
    
    setState(() {
      _isSearching = false;
    });
    _searchFocusNode.unfocus();
    
    ref.read(searchStateProvider.notifier).searchProducts(
      query: query,
      category: widget.category,
    );
  }

  String _getCategoryName(String categoryId) {
    switch (categoryId) {
      // 실제 백엔드에 존재하는 카테고리들
      case 'C-FASHION-SHOES':
        return '신발';
      case 'C-FASHION-CLOTHING-WOMEN':
        return '여성의류';
      case 'C-DIGITAL-PHONE':
        return '휴대폰·태블릿';
      case 'C-HOME-KITCHEN':
        return '주방용품';
      case 'C-BEAUTY-SKINCARE':
        return '스킨케어';
      case 'C-BEAUTY-COSMETIC':
        return '화장품';
      case 'C-SPORTS-FITNESS':
        return '스포츠·피트니스';
      case 'C-FOOD-MEAT-EGG':
        return '축산·계란';
      case 'C-PET-DOG':
        return '강아지용품';
      
      default:
        // 카테고리 코드를 읽기 쉬운 이름으로 변환
        return categoryId
            .replaceAll('C-', '')
            .replaceAll('-', ' ')
            .toLowerCase()
            .split(' ')
            .map((word) => word[0].toUpperCase() + word.substring(1))
            .join(' ');
    }
  }
}

class _PopularSearchTermsSection extends StatelessWidget {
  const _PopularSearchTermsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '인기 검색어',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: const Center(
            child: Text('인기 검색어 목록 (구현 예정)'),
          ),
        ),
      ],
    );
  }
}

class _RecentSearchesSection extends StatelessWidget {
  const _RecentSearchesSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '최근 검색어',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TextButton(
              onPressed: () {
                // Clear recent searches
              },
              child: const Text('전체 삭제'),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: const Center(
            child: Text('최근 검색어 목록 (구현 예정)'),
          ),
        ),
      ],
    );
  }
}

class _SearchSuggestionsSection extends StatelessWidget {
  const _SearchSuggestionsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '추천 검색어',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: const Center(
            child: Text('추천 검색어 목록 (구현 예정)'),
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  
  const _FilterChip({
    required this.label,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        // Handle filter selection
      },
      backgroundColor: Colors.grey[100],
      selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }
}