import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/search_history_service.dart';

final searchHistoryServiceProvider = Provider<SearchHistoryService>((ref) {
  return SearchHistoryService();
});

final searchHistoryProvider = StateNotifierProvider<SearchHistoryNotifier, List<String>>((ref) {
  return SearchHistoryNotifier(ref.read(searchHistoryServiceProvider));
});

class SearchHistoryNotifier extends StateNotifier<List<String>> {
  final SearchHistoryService _service;

  SearchHistoryNotifier(this._service) : super([]) {
    loadSearchHistory();
  }

  /// 검색 히스토리 로드
  Future<void> loadSearchHistory() async {
    final searches = await _service.getRecentSearches();
    state = searches;
  }

  /// 검색어 추가
  Future<void> addSearchTerm(String term) async {
    await _service.addSearchTerm(term);
    await loadSearchHistory();
  }

  /// 특정 검색어 삭제
  Future<void> removeSearchTerm(String term) async {
    await _service.removeSearchTerm(term);
    await loadSearchHistory();
  }

  /// 전체 검색어 삭제
  Future<void> clearAllSearches() async {
    await _service.clearAllSearches();
    state = [];
  }
}