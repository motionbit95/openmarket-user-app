class ApiConstants {
  // Base URL (개발환경에서는 localhost 사용)
  static const String baseUrl = 'http://localhost:3000';
  
  // API Endpoints
  static const String recommendations = '/recommendations';
  static const String search = '/search';
  static const String recentlyViewed = '/recently-viewed';
  static const String notifications = '/notifications';
  
  // Recommendation endpoints
  static const String personalizedRecommendations = '$recommendations/personalized';
  static const String popularRecommendations = '$recommendations/popular';
  static const String relatedRecommendations = '$recommendations/related';
  static const String categoryRecommendations = '$recommendations/category';
  
  // Search endpoints
  static const String searchSuggestions = '$search/suggestions';
  static const String searchFilters = '$search/filters';
  static const String popularTerms = '$search/popular-terms';
  
  // Recently viewed endpoints
  static const String recentlyViewedRecommendations = '$recentlyViewed/recommendations';
  static const String clearRecentlyViewed = '$recentlyViewed/clear';
  
  // Notification endpoints
  static const String unreadCount = '$notifications/unread-count';
  static const String readAll = '$notifications/read-all';
  
  // Default limits
  static const int defaultLimit = 20;
  static const int homeRecommendationLimit = 10;
  static const int searchSuggestionLimit = 5;
  static const int relatedProductLimit = 6;
}