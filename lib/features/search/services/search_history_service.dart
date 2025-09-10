import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  static const String _recentSearchesKey = 'recent_searches';
  static const String _popularSearchesKey = 'popular_searches';
  static const String _searchStatsKey = 'search_stats';
  static const int _maxHistorySize = 20;
  static const int _maxPopularSize = 10;

  /// 최근 검색어 목록 조회
  Future<List<String>> getRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_recentSearchesKey) ?? [];
    } catch (e) {
      return [];
    }
  }

  /// 검색어 추가
  Future<void> addSearchTerm(String term) async {
    if (term.trim().isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final searches = await getRecentSearches();

      // 중복 제거
      searches.remove(term);

      // 맨 앞에 추가
      searches.insert(0, term);

      // 최대 개수 제한
      if (searches.length > _maxHistorySize) {
        searches.removeRange(_maxHistorySize, searches.length);
      }

      await prefs.setStringList(_recentSearchesKey, searches);
      
      // 검색 통계 업데이트
      await _updateSearchStats(term);
    } catch (e) {
      // 저장 실패 시 무시
    }
  }

  /// 특정 검색어 삭제
  Future<void> removeSearchTerm(String term) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final searches = await getRecentSearches();
      
      searches.remove(term);
      await prefs.setStringList(_recentSearchesKey, searches);
    } catch (e) {
      // 삭제 실패 시 무시
    }
  }

  /// 최근 검색어 전체 삭제
  Future<void> clearAllSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_recentSearchesKey);
    } catch (e) {
      // 삭제 실패 시 무시
    }
  }

  /// 검색어가 존재하는지 확인
  Future<bool> hasSearchTerm(String term) async {
    final searches = await getRecentSearches();
    return searches.contains(term);
  }

  /// 인기 검색어 조회
  Future<List<String>> getPopularSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statsJson = prefs.getString(_searchStatsKey);
      
      if (statsJson == null) {
        return _getDefaultPopularSearches();
      }
      
      // 통계에서 인기 검색어 추출 (구현 생략 - 실제로는 JSON 파싱)
      return _getDefaultPopularSearches();
    } catch (e) {
      return _getDefaultPopularSearches();
    }
  }

  /// 검색 통계 업데이트
  Future<void> _updateSearchStats(String term) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statsJson = prefs.getString(_searchStatsKey);
      
      // 실제 구현에서는 검색어별 카운트를 관리
      // 여기서는 간단히 처리
    } catch (e) {
      // 업데이트 실패 시 무시
    }
  }

  /// 기본 인기 검색어
  List<String> _getDefaultPopularSearches() {
    return [
      '아이폰 케이스',
      '무선 이어폰',
      '운동화',
      '백팩',
      '마스크팩',
      '블루투스 스피커',
      '텀블러',
      '키보드',
    ];
  }
}