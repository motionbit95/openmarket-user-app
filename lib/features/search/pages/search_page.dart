import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/providers/product_provider.dart';
import '../../../shared/widgets/product_card.dart';
import '../../../shared/widgets/responsive_layout.dart';
import '../../../shared/models/category_model.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/search_suggestions.dart';
import '../providers/search_history_provider.dart';
import '../../../core/utils/debouncer.dart';

class SearchPage extends ConsumerStatefulWidget {
  final String? initialQuery;
  final String? category;

  const SearchPage({super.key, this.initialQuery, this.category});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late TextEditingController _searchController;
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;
  String _selectedSort = '최신순';
  bool _freeShippingOnly = false;
  late final Debouncer _debouncer;

  final List<String> _sortOptions = ['최신순', '낮은 가격순', '높은 가격순', '인기순'];

  String _getSortValue(String sortOption) {
    switch (sortOption) {
      case '최신순':
        return 'latest';
      case '낮은 가격순':
        return 'price_low';
      case '높은 가격순':
        return 'price_high';
      case '인기순':
        return 'popular';
      default:
        return 'latest';
    }
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
    _debouncer = Debouncer(milliseconds: 300);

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
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchStateProvider);

    // 카테고리명 가져오기
    String? categoryName;
    if (widget.category != null) {
      categoryName = _getCategoryName(widget.category!);
    }

    return ResponsiveScaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.backgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, size: 28),
                  onPressed: () => context.pop(),
                  splashRadius: 24,
                ),
                if (categoryName != null && categoryName.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Row(
                      children: [
                        Icon(Icons.tag, color: AppTheme.primaryColor, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          categoryName,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        color: AppTheme.backgroundColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 검색 input을 body 최상단에 배치
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.defaultPadding,
                20,
                AppConstants.defaultPadding,
                0,
              ),
              child: SearchBarWidget(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onSubmitted: (query) {
                  if (query.isNotEmpty) {
                    _performSearch();
                  }
                },
                onChanged: (query) {
                  setState(() {
                    _isSearching =
                        query.isNotEmpty && _searchFocusNode.hasFocus;
                  });
                  
                  // 디바운스 적용한 실시간 검색 제안
                  if (query.isNotEmpty) {
                    _debouncer.run(() {
                      // 여기에 검색 제안 로직 추가 가능
                    });
                  }
                },
              ),
            ),
            // 검색 중이 아닐 때만 아래 위젯들 노출
            if (!_isSearching) ...[
              // 검색어 노출 (카테고리명은 앱바로 이동, 검색어만 노출)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.defaultPadding,
                  12,
                  AppConstants.defaultPadding,
                  0,
                ),
                child: _buildKeywordHeaderWithoutCategory(),
              ),
              // 검색결과/정렬/필터 바
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    // 총 개수
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.list_alt,
                            size: 18,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '총 ${searchState.searchResults.length}개',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryColor,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // 정렬순 Select (맨 끝)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedSort,
                          items: _sortOptions
                              .map(
                                (option) => DropdownMenuItem(
                                  value: option,
                                  child: Text(option),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedSort = value;
                              });
                              // 정렬 변경 시 changeSort 메서드 호출
                              ref.read(searchStateProvider.notifier)
                                .changeSort(_getSortValue(value));
                            }
                          },
                          style: Theme.of(context).textTheme.bodyMedium,
                          borderRadius: BorderRadius.circular(12),
                          icon: const Icon(Icons.keyboard_arrow_down),
                          dropdownColor: Colors.white,
                          elevation: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // 무료배송 옵션 (아래로, Switch로)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding,
                  vertical: 0,
                ),
                child: Row(
                  children: [
                    Transform.scale(
                      scale: 0.9,
                      child: Switch(
                        value: _freeShippingOnly,
                        onChanged: (selected) {
                          setState(() {
                            _freeShippingOnly = selected;
                          });
                          _performSearch();
                        },
                        activeColor: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '무료배송만 보기',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _freeShippingOnly
                            ? AppTheme.primaryColor
                            : AppTheme.textSecondary,
                        fontWeight: _freeShippingOnly
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // 메인 콘텐츠
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _isSearching
                    ? SearchSuggestions(
                        key: const ValueKey('suggestions'),
                        query: _searchController.text,
                        onSuggestionTap: (suggestion) {
                          _searchController.text = suggestion;
                          _searchFocusNode.unfocus();
                          _performSearch();
                        },
                      )
                    : _buildSearchResults(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 카테고리명은 앱바로 이동, 검색어만 노출
  Widget _buildKeywordHeaderWithoutCategory() {
    final searchState = ref.watch(searchStateProvider);
    String keyword = '';
    // 카테고리명은 앱바에서 처리, 여기서는 검색어만
    if (searchState.currentQuery != null &&
        searchState.currentQuery!.isNotEmpty) {
      keyword = searchState.currentQuery!;
    }
    if (keyword.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        Icon(Icons.search, color: AppTheme.primaryColor, size: 22),
        const SizedBox(width: 8),
        Text(
          keyword,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
      ],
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

    // 무료배송 필터 적용
    final filteredProducts = _freeShippingOnly
        ? searchState.searchResults
              .where((p) => p.freeShipping == true)
              .toList()
        : searchState.searchResults;

    if (filteredProducts.isEmpty && !searchState.isLoading) {
      return _buildEmptyState();
    }

    return _buildProductGrid(filteredProducts, searchState.isLoading);
  }

  Widget _buildProductGrid(List<Product> products, bool isLoading) {
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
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
            // 상품 그리드
            ProductGrid(
              products: products,
              crossAxisCount: 2,
              padding: EdgeInsets.zero,
              crossAxisSpacing: 16,
              mainAxisSpacing: 20,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
            ),
            // 로딩 카드들 (더 로드할 때)
            if (isLoading && products.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    2,
                    (index) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: _buildLoadingCard(),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return GridView.builder(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => _buildLoadingCard(),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 10,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    height: 18,
                    width: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(6),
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 72,
              color: AppTheme.primaryColor.withValues(alpha: 0.18),
            ),
            const SizedBox(height: 20),
            Text(
              '검색 결과가 없습니다',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '다른 검색어로 시도해보세요',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.textLight),
            ),
            const SizedBox(height: 28),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
                side: BorderSide(color: AppTheme.primaryColor, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                _searchController.clear();
                _searchFocusNode.requestFocus();
              },
              icon: const Icon(Icons.refresh, size: 20),
              label: const Text(
                '다시 검색',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 72,
              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.18),
            ),
            const SizedBox(height: 20),
            Text(
              '검색 중 오류가 발생했습니다',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              error,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                side: BorderSide(
                  color: Theme.of(context).colorScheme.error,
                  width: 1.2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              onPressed: _performSearch,
              icon: const Icon(Icons.refresh, size: 20),
              label: const Text(
                '다시 시도',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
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

    // 검색어를 히스토리에 추가
    if (query.isNotEmpty) {
      ref.read(searchHistoryProvider.notifier).addSearchTerm(query);
    }

    ref
        .read(searchStateProvider.notifier)
        .searchProducts(
          query: query, 
          category: widget.category,
          sortBy: _getSortValue(_selectedSort),
        );
  }

  String _getCategoryName(String categoryId) {
    return CategoryData.getCategoryName(categoryId);
  }
}
