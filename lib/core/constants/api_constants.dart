class ApiConstants {
  // Base URL - 개발/운영 환경에 따라 변경
  static const String baseUrl = 'http://localhost:3000'; // 로컬 개발 환경
  // static const String baseUrl = 'https://api.openmarket.com'; // 운영 환경

  // API Endpoints
  static const String auth = '/auth';
  static const String users = '/users';
  static const String products = '/products';
  static const String categories = '/categories';
  static const String orders = '/orders';
  static const String cart = '/cart';
  static const String wishlist = '/user-like-products';
  static const String notices = '/notices';
  static const String faq = '/faq';
  static const String inquiry = '/inquiries';
  static const String terms = '/terms';
  static const String reviews = '/reviews';
  static const String banners = '/banners';
  static const String addresses = '/address';
  static const String coupons = '/coupons';
  static const String payments = '/payments';
  static const String attachments = '/attachments';
  static const String recommendations = '/recommendations';
  static const String search = '/search';
  static const String recentlyViewed = '/recently-viewed';
  static const String notifications = '/notifications';

  // Auth endpoints
  static const String login = '$auth/login';
  static const String register = '$auth/register';
  static const String logout = '$auth/logout';
  static const String refresh = '$auth/refresh';
  static const String forgotPassword = '$auth/forgot-password';
  static const String resetPassword = '$auth/reset-password';
  static const String verifyEmail = '$auth/verify-email';

  // User endpoints
  static const String profile = '$users/profile';
  static const String updateProfile = '$users/update';
  static const String changePassword = '$users/change-password';
  static const String deleteAccount = '$users/delete';

  // Address endpoints
  static const String userAddresses = addresses;
  static const String defaultAddress = '$addresses/default';

  // Recommendation endpoints
  static const String personalizedRecommendations =
      '$recommendations/personalized';
  static const String popularRecommendations = '$recommendations/popular';
  static const String relatedRecommendations = '$recommendations/related';
  static const String categoryRecommendations = '$recommendations/category';

  // Search endpoints
  static const String searchSuggestions = '$search/suggestions';
  static const String searchFilters = '$search/filters';
  static const String popularTerms = '$search/popular-terms';

  // Recently viewed endpoints
  static const String recentlyViewedRecommendations =
      '$recentlyViewed/recommendations';
  static const String clearRecentlyViewed = '$recentlyViewed/clear';

  // Notification endpoints
  static const String unreadCount = '$notifications/unread-count';
  static const String readAll = '$notifications/read-all';

  // HTTP Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Request Timeouts (in seconds)
  static const int connectTimeout = 30;
  static const int receiveTimeout = 30;
  static const int sendTimeout = 30;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  static const int defaultLimit = 20;
  static const int homeRecommendationLimit = 10;
  static const int searchSuggestionLimit = 5;
  static const int relatedProductLimit = 6;

  // Image Upload
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];

  // File Upload
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedFileTypes = [
    'pdf',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'ppt',
    'pptx',
    'txt',
    'hwp',
  ];

  // Cache Settings
  static const Duration cacheExpiry = Duration(minutes: 5);
  static const Duration longCacheExpiry = Duration(hours: 1);

  // API Response Codes
  static const int success = 200;
  static const int created = 201;
  static const int noContent = 204;
  static const int badRequest = 400;
  static const int unauthorized = 401;
  static const int forbidden = 403;
  static const int notFound = 404;
  static const int conflict = 409;
  static const int internalServerError = 500;
}
