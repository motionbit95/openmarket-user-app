import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/pages/home_page.dart';
import '../../features/search/pages/search_page.dart';
import '../../features/category/pages/category_search_page.dart';
import '../../features/notifications/pages/notifications_page.dart';
import '../../features/profile/pages/profile_page.dart';
import '../../features/product_detail/pages/product_detail_page.dart';
import '../../features/cart/pages/cart_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/signup_page.dart';
import '../../features/auth/pages/password_reset_page.dart';
import '../../features/auth/pages/terms_agreement_page.dart';
import '../../features/profile/pages/profile_edit_page.dart';
import '../../features/profile/pages/password_change_page.dart';
import '../../features/profile/pages/address_list_page.dart';
import '../../features/profile/pages/address_form_page.dart';
import '../../features/profile/pages/order_list_page.dart';
import '../../features/profile/pages/wishlist_page.dart';
import '../../features/profile/pages/faq_page.dart';
import '../../features/profile/pages/inquiry_list_page.dart';
import '../../features/profile/pages/inquiry_create_page.dart';
import '../../features/profile/pages/inquiry_detail_page.dart';
import '../../features/profile/pages/notice_list_page.dart';
import '../../features/profile/pages/terms_of_service_page.dart';
import '../../features/profile/pages/privacy_policy_page.dart';
import '../../features/profile/pages/recently_viewed_page.dart';
import '../../features/profile/pages/coupon_wallet_page.dart';
import '../../features/profile/pages/notification_settings_page.dart';
import '../../features/profile/pages/order_detail_page.dart';
import '../../features/payment/pages/payment_method_page.dart';
import '../../features/payment/pages/payment_process_page.dart';
import '../../features/payment/pages/payment_failure_page.dart';
import '../../shared/models/payment_models.dart';
import '../../shared/widgets/main_layout.dart';
import '../../test_payment_page.dart';

class AppRoutes {
  // Main routes
  static const String home = '/';
  static const String search = '/search';
  static const String category = '/category';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String cart = '/cart';
  
  // Detail routes
  static const String productDetail = '/product/:id';
  
  // Auth routes
  static const String login = '/login';
  static const String termsAgreement = '/terms-agreement';
  static const String signup = '/signup';
  static const String passwordReset = '/password-reset';
  
  // Category detail
  static const String categoryDetail = '/category/:categoryId';
  static const String categorySearch = '/category-search';
  
  // Search result
  static const String searchResult = '/search/result';
  
  // Profile routes
  static const String profileEdit = '/profile/edit';
  static const String passwordChange = '/profile/password-change';
  static const String addressList = '/profile/addresses';
  static const String addressAdd = '/profile/addresses/add';
  static const String addressEdit = '/profile/addresses/edit';
  static const String orders = '/profile/orders';
  static const String wishlist = '/profile/wishlist';
  static const String faq = '/profile/faq';
  static const String inquiry = '/profile/inquiry';
  static const String inquiryCreate = '/profile/inquiry/create';
  static const String notice = '/profile/notice';
  static const String termsOfService = '/profile/terms-of-service';
  static const String privacyPolicy = '/profile/privacy-policy';
  static const String recentlyViewed = '/profile/recently-viewed';
  static const String coupons = '/profile/coupons';
  static const String notificationSettings = '/profile/notification-settings';
  
  // Payment routes
  static const String paymentMethod = '/payment/method';
  static const String paymentProcess = '/payment/process';
  static const String paymentFailure = '/payment/failure';
  
  // Test routes
  static const String testPayment = '/test/payment';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    // Auth routes (without shell)
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.termsAgreement,
      builder: (context, state) => const TermsAgreementPage(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      builder: (context, state) => const SignupPage(),
    ),
    GoRoute(
      path: AppRoutes.passwordReset,
      builder: (context, state) => const PasswordResetPage(),
    ),
    
    // Main app with bottom navigation shell
    ShellRoute(
      builder: (context, state, child) => MainLayout(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.home,
          pageBuilder: (context, state) => NoTransitionPage(
            key: state.pageKey,
            child: const HomePage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.search,
          pageBuilder: (context, state) {
            final query = state.uri.queryParameters['q'];
            final category = state.uri.queryParameters['category'];
            return NoTransitionPage(
              key: state.pageKey,
              child: SearchPage(
                initialQuery: query,
                category: category,
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.category,
          pageBuilder: (context, state) {
            final selectedCategory = state.uri.queryParameters['selectedCategory'];
            return NoTransitionPage(
              key: state.pageKey,
              child: CategorySearchPage(selectedCategory: selectedCategory),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.notifications,
          pageBuilder: (context, state) => NoTransitionPage(
            key: state.pageKey,
            child: const NotificationsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.profile,
          pageBuilder: (context, state) => NoTransitionPage(
            key: state.pageKey,
            child: const ProfilePage(),
          ),
        ),
      ],
    ),
    
    // Cart page (full screen)
    GoRoute(
      path: AppRoutes.cart,
      builder: (context, state) => const CartPage(),
    ),
    
    
    // Detail pages (full screen)
    GoRoute(
      path: AppRoutes.productDetail,
      builder: (context, state) {
        final productId = state.pathParameters['id']!;
        return ProductDetailPage(productId: productId);
      },
    ),
    
    // Profile pages (full screen)
    GoRoute(
      path: AppRoutes.profileEdit,
      builder: (context, state) => const ProfileEditPage(),
    ),
    GoRoute(
      path: AppRoutes.passwordChange,
      builder: (context, state) => const PasswordChangePage(),
    ),
    GoRoute(
      path: AppRoutes.addressList,
      builder: (context, state) => const AddressListPage(),
    ),
    GoRoute(
      path: AppRoutes.addressAdd,
      builder: (context, state) => const AddressFormPage(),
    ),
    GoRoute(
      path: '/profile/addresses/edit/:addressId',
      builder: (context, state) {
        final addressId = state.pathParameters['addressId']!;
        return AddressFormPage(addressId: addressId);
      },
    ),
    GoRoute(
      path: '/profile/orders/:orderId',
      builder: (context, state) {
        final orderId = state.pathParameters['orderId']!;
        return OrderDetailPage(orderId: orderId);
      },
    ),
    
    // Additional profile pages
    GoRoute(
      path: AppRoutes.orders,
      builder: (context, state) => const OrderListPage(),
    ),
    GoRoute(
      path: AppRoutes.wishlist,
      builder: (context, state) => const WishlistPage(),
    ),
    GoRoute(
      path: AppRoutes.faq,
      builder: (context, state) => const FaqPage(),
    ),
    GoRoute(
      path: AppRoutes.inquiry,
      builder: (context, state) => const InquiryListPage(),
    ),
    GoRoute(
      path: AppRoutes.inquiryCreate,
      builder: (context, state) => const InquiryCreatePage(),
    ),
    GoRoute(
      path: '/profile/inquiry/:inquiryId',
      builder: (context, state) {
        final inquiryId = state.pathParameters['inquiryId']!;
        return InquiryDetailPage(inquiryId: inquiryId);
      },
    ),
    GoRoute(
      path: AppRoutes.notice,
      builder: (context, state) => const NoticeListPage(),
    ),
    GoRoute(
      path: AppRoutes.termsOfService,
      builder: (context, state) => const TermsOfServicePage(),
    ),
    GoRoute(
      path: AppRoutes.privacyPolicy,
      builder: (context, state) => const PrivacyPolicyPage(),
    ),
    GoRoute(
      path: AppRoutes.recentlyViewed,
      builder: (context, state) => const RecentlyViewedPage(),
    ),
    GoRoute(
      path: AppRoutes.coupons,
      builder: (context, state) => const CouponWalletPage(),
    ),
    GoRoute(
      path: AppRoutes.notificationSettings,
      builder: (context, state) => const NotificationSettingsPage(),
    ),
    
    // Payment routes (full screen)
    GoRoute(
      path: AppRoutes.paymentMethod,
      builder: (context, state) => const PaymentMethodPage(),
    ),
    GoRoute(
      path: AppRoutes.paymentProcess,
      builder: (context, state) {
        final paymentResponse = state.extra as PaymentResponse?;
        if (paymentResponse == null) {
          return const Scaffold(
            body: Center(
              child: Text('결제 정보를 찾을 수 없습니다.'),
            ),
          );
        }
        return PaymentProcessPage(paymentResponse: paymentResponse);
      },
    ),
    GoRoute(
      path: AppRoutes.paymentFailure,
      builder: (context, state) {
        final params = state.uri.queryParameters;
        final errorMessage = params['error'] ?? '결제에 실패했습니다.';
        final failureReason = params['reason'];
        
        return PaymentFailurePage(
          errorMessage: errorMessage,
          failureReason: failureReason,
        );
      },
    ),
    
    // Test routes
    GoRoute(
      path: AppRoutes.testPayment,
      builder: (context, state) => const TestPaymentPage(),
    ),
  ],
  
  // Error handler
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.black87,
          ),
          const SizedBox(height: 16),
          Text(
            '페이지를 찾을 수 없습니다',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            state.error?.toString() ?? '알 수 없는 오류',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('홈으로 돌아가기'),
          ),
        ],
      ),
    ),
  ),
);

// Navigation helper extension
extension AppRouterExtension on GoRouter {
  void goToProduct(String productId) {
    go('/product/$productId');
  }
  
  void goToCategory(String categoryId) {
    go('/category/$categoryId');
  }
  
  void goToSearchResult(String query) {
    go('/search/result?q=${Uri.encodeComponent(query)}');
  }
}