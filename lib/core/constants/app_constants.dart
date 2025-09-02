class AppConstants {
  // App Info
  static const String appName = '오픈마켓';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String recentSearchesKey = 'recent_searches';
  static const String favoriteProductsKey = 'favorite_products';
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  
  static const double defaultRadius = 8.0;
  static const double smallRadius = 4.0;
  static const double largeRadius = 16.0;
  
  // Grid settings
  static const int gridCrossAxisCount = 2;
  static const double gridAspectRatio = 0.8;
  
  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Debounce settings
  static const Duration searchDebounce = Duration(milliseconds: 500);
  
  // Cache settings
  static const Duration cacheExpiry = Duration(hours: 1);
  
  // Image placeholder
  static const String placeholderImage = 'assets/images/placeholder.png';
  static const String defaultAvatar = 'assets/images/default_avatar.png';
  
  // Bottom navigation
  static const List<String> bottomNavLabels = [
    '홈',
    '카테고리',
    '검색',
    '알림',
    '마이페이지'
  ];
}