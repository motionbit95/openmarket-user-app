import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/navigation/app_router.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/responsive_layout.dart';
import '../../../shared/providers/auth_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.watch(isLoggedInProvider);
    final currentUser = ref.watch(currentUserProvider);
    final isLoading = ref.watch(authLoadingProvider);

    return ResponsiveScaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          '마이페이지',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (isLoggedIn)
            IconButton(
              icon: Icon(Icons.settings, color: Colors.black54),
              onPressed: () {
                context.push('/profile/settings');
              },
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: isLoggedIn
                  ? _buildLoggedInView(context, ref, currentUser)
                  : _buildLoggedOutView(context),
            ),
    );
  }

  Widget _buildLoggedOutView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 80),

          // Profile Icon with clean design
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_outline,
              size: 50,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 32),

          // Login Message
          Text(
            '로그인이 필요합니다',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),

          const SizedBox(height: 48),

          // Login Button
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              onPressed: () => context.push(AppRoutes.login),
              child: const Text('로그인'),
            ),
          ),
          const SizedBox(height: 16),

          // Sign Up Button
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              onPressed: () => context.push(AppRoutes.termsAgreement),
              type: ButtonType.outlined,
              child: const Text('회원가입'),
            ),
          ),

          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildLoggedInView(BuildContext context, WidgetRef ref, currentUser) {
    return Column(
      children: [
        // Profile Header
        Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Theme.of(context).primaryColor,
                child: const Icon(Icons.person, color: Colors.white, size: 30),
              ),
              const SizedBox(width: AppConstants.defaultPadding),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${currentUser?.user_name ?? '사용자'}님',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currentUser?.email ?? '',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () {
                  context.push('/profile/edit');
                },
                icon: const Icon(Icons.edit),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppConstants.largePadding),

        // Menu Items
        _buildMenuSection('쇼핑', [
          _buildMenuItem(
            icon: Icons.shopping_bag_outlined,
            title: '주문내역',
            onTap: () {
              context.push('/profile/orders');
            },
          ),
          _buildMenuItem(
            icon: Icons.favorite_outline,
            title: '찜한 상품',
            onTap: () {
              context.push('/profile/wishlist');
            },
          ),
          _buildMenuItem(
            icon: Icons.history,
            title: '최근 본 상품',
            onTap: () {
              context.push('/profile/recently-viewed');
            },
          ),
          _buildMenuItem(
            icon: Icons.local_offer_outlined,
            title: '쿠폰함',
            onTap: () {
              context.push('/profile/coupons');
            },
          ),
        ]),

        const SizedBox(height: AppConstants.largePadding),

        _buildMenuSection('고객센터', [
          _buildMenuItem(
            icon: Icons.help_outline,
            title: '자주 묻는 질문',
            onTap: () {
              context.push('/profile/faq');
            },
          ),
          _buildMenuItem(
            icon: Icons.contact_support_outlined,
            title: '문의하기',
            onTap: () {
              context.push('/profile/inquiry');
            },
          ),
          _buildMenuItem(
            icon: Icons.announcement_outlined,
            title: '공지사항',
            onTap: () {
              context.push('/profile/notice');
            },
          ),
        ]),

        const SizedBox(height: AppConstants.largePadding),

        _buildMenuSection('설정', [
          _buildMenuItem(
            icon: Icons.person_outline,
            title: '개인정보 수정',
            onTap: () {
              context.push('/profile/edit');
            },
          ),
          _buildMenuItem(
            icon: Icons.notifications_outlined,
            title: '알림 설정',
            onTap: () {
              _showFeatureComingSoon(context, '알림 설정');
            },
          ),
          _buildMenuItem(
            icon: Icons.security,
            title: '보안 설정',
            onTap: () {
              context.push('/profile/password-change');
            },
          ),
        ]),

        const SizedBox(height: AppConstants.largePadding),

        _buildMenuSection('약관 및 정책', [
          _buildMenuItem(
            icon: Icons.description_outlined,
            title: '이용약관',
            onTap: () {
              context.push('/profile/terms-of-service');
            },
          ),
          _buildMenuItem(
            icon: Icons.privacy_tip_outlined,
            title: '개인정보 처리방침',
            onTap: () {
              context.push('/profile/privacy-policy');
            },
          ),
        ]),

        const SizedBox(height: AppConstants.largePadding),

        // Logout Button
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            onPressed: () {
              _showLogoutDialog(context, ref);
            },
            type: ButtonType.outlined,
            child: Text('로그아웃', style: TextStyle(color: Colors.grey[700])),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuSection(String title, List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),
          ...items,
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Row(
          children: [
            Icon(icon, size: 24, color: Colors.grey[600]),
            const SizedBox(width: AppConstants.defaultPadding),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 16))),
            trailing ??
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[400],
                ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('정말 로그아웃하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('로그아웃되었습니다')));
              }
            },
            child: Text(
              '로그아웃',
              style: TextStyle(color: Theme.of(context).primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showFeatureComingSoon(BuildContext context, String featureName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.construction, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$featureName 기능은 곧 출시 예정입니다!',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange[700],
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
