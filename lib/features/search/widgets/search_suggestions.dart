import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/providers/product_provider.dart';
import '../providers/search_history_provider.dart';

class SearchSuggestions extends ConsumerWidget {
  final String query;
  final Function(String) onSuggestionTap;

  const SearchSuggestions({
    super.key,
    required this.query,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (query.isEmpty) {
      return _buildInitialState(context, ref);
    }

    final suggestionsAsync = ref.watch(searchSuggestionsProvider(query));

    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          // 자동완성 결과
          Expanded(
            child: suggestionsAsync.when(
              data: (suggestions) => _buildSuggestionsList(context, suggestions),
              loading: () => _buildLoadingState(),
              error: (error, stackTrace) => _buildErrorState(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialState(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPopularSearches(context, ref),
          const SizedBox(height: 32),
          _buildRecentSearches(context, ref),
          const SizedBox(height: 32),
          _buildRecommendedKeywords(context, ref),
        ],
      ),
    );
  }

  Widget _buildSuggestionsList(BuildContext context, List<String> suggestions) {
    if (suggestions.isEmpty) {
      return _buildNoSuggestions(context);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return ListTile(
          leading: const Icon(
            Icons.search,
            color: AppTheme.textSecondary,
            size: 20,
          ),
          title: RichText(
            text: TextSpan(
              children: _buildHighlightedText(suggestion, query, context),
            ),
          ),
          trailing: IconButton(
            icon: const Icon(
              Icons.north_west,
              size: 16,
              color: AppTheme.textSecondary,
            ),
            onPressed: () => onSuggestionTap(suggestion),
          ),
          onTap: () => onSuggestionTap(suggestion),
        );
      },
    );
  }

  Widget _buildPopularSearches(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<String>>(
      future: ref.read(searchHistoryServiceProvider).getPopularSearches(),
      builder: (context, snapshot) {
        final popularSearches = snapshot.data ?? [
          '아이폰 케이스',
          '무선 이어폰',
          '운동화',
          '백팩',
          '마스크팩',
          '블루투스 스피커',
          '텀블러',
          '키보드',
        ];

        return _buildPopularSearchesContent(context, popularSearches);
      },
    );
  }

  Widget _buildPopularSearchesContent(BuildContext context, List<String> popularSearches) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.trending_up,
              size: 20,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 8),
            Text(
              '인기 검색어',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: popularSearches.length,
          itemBuilder: (context, index) {
            return InkWell(
              onTap: () => onSuggestionTap(popularSearches[index]),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      '${index + 1}',
                      style: AppTheme.bodySmall.copyWith(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        popularSearches[index],
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentSearches(BuildContext context, WidgetRef ref) {
    final recentSearches = ref.watch(searchHistoryProvider);

    if (recentSearches.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.history,
                  size: 20,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  '최근 검색어',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () async {
                await ref.read(searchHistoryProvider.notifier).clearAllSearches();
              },
              child: Text(
                '전체 삭제',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: recentSearches.map((search) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => onSuggestionTap(search),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                      child: Text(
                        search,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      await ref.read(searchHistoryProvider.notifier).removeSearchTerm(search);
                    },
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
                      child: Icon(
                        Icons.close,
                        size: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRecommendedKeywords(BuildContext context, WidgetRef ref) {
    final recommendedKeywords = [
      '신상품',
      '베스트',
      '세일',
      '무료배송',
      '당일발송',
      '리뷰많은',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.lightbulb_outline,
              size: 20,
              color: AppTheme.accentColor,
            ),
            const SizedBox(width: 8),
            Text(
              '추천 검색어',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: recommendedKeywords.map((keyword) {
            return InkWell(
              onTap: () => onSuggestionTap(keyword),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.accentColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  keyword,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.accentColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              '검색어 추천을 불러올 수 없습니다',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSuggestions(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 48,
              color: AppTheme.textLight,
            ),
            const SizedBox(height: 16),
            Text(
              '검색어 추천이 없습니다',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _buildHighlightedText(String text, String query, BuildContext context) {
    if (query.isEmpty) {
      return [
        TextSpan(
          text: text,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ];
    }

    final spans = <TextSpan>[];
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    
    int start = 0;
    int index = lowerText.indexOf(lowerQuery);
    
    while (index != -1) {
      // 하이라이트 이전 텍스트
      if (index > start) {
        spans.add(
          TextSpan(
            text: text.substring(start, index),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        );
      }
      
      // 하이라이트된 텍스트
      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
      );
      
      start = index + query.length;
      index = lowerText.indexOf(lowerQuery, start);
    }
    
    // 남은 텍스트
    if (start < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(start),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    
    return spans;
  }
}