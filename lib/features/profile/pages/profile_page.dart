import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/navigation/app_router.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/providers/auth_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.watch(isLoggedInProvider);
    final currentUser = ref.watch(currentUserProvider);
    final isLoading = ref.watch(authLoadingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('마이페이지'),
        actions: [
          if (isLoggedIn)
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                // Navigate to settings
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
    return Column(
      children: [
        const SizedBox(height: 40),
        
        // Profile Icon
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.person_outline,
            size: 50,
            color: Colors.grey[400],
          ),
        ),
        const SizedBox(height: AppConstants.largePadding),
        
        // Login Message
        Text(
          '로그인이 필요합니다',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        
        Text(
          '로그인하고 다양한 혜택을 만나보세요',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: AppConstants.largePadding),
        
        // Login Button
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            onPressed: () => context.push(AppRoutes.login),
            child: const Text('로그인'),
          ),
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Sign Up Button
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            onPressed: () => context.push(AppRoutes.signup),
            type: ButtonType.outlined,
            child: const Text('회원가입'),
          ),
        ),
        const SizedBox(height: AppConstants.largePadding),
        
        // Guest Features
        Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: AppConstants.smallPadding),
                  Text(
                    '비회원도 이용 가능한 서비스',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              
              _buildGuestServiceItem(
                icon: Icons.search,
                title: '상품 검색',
                onTap: () => context.go('/search'),
              ),
              _buildGuestServiceItem(
                icon: Icons.category,
                title: '카테고리 둘러보기',
                onTap: () => context.go('/category'),
              ),
              _buildGuestServiceItem(
                icon: Icons.shopping_bag_outlined,
                title: '상품 정보 보기',
                onTap: () => context.go('/'),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AppConstants.largePadding),
        
        // Benefits of Login
        Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).primaryColor.withValues(alpha: 0.1),
                Theme.of(context).primaryColor.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '로그인하면 더 많은 혜택이!',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              
              _buildBenefitItem('🛒', '장바구니 및 주문 관리'),
              _buildBenefitItem('💖', '찜한 상품 저장'),
              _buildBenefitItem('🔔', '맞춤 알림 서비스'),
              _buildBenefitItem('🎁', '회원 전용 쿠폰 및 할인'),
              _buildBenefitItem('📊', '개인화된 상품 추천'),
            ],
          ),
        ),
      ],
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
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: AppConstants.defaultPadding),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${currentUser?.user_name ?? '사용자'}님',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currentUser?.email ?? '',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              
              IconButton(
                onPressed: () {
                  // Edit profile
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
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.favorite_outline,
            title: '찜한 상품',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.history,
            title: '최근 본 상품',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.local_offer_outlined,
            title: '쿠폰함',
            onTap: () {},
          ),
        ]),
        
        const SizedBox(height: AppConstants.largePadding),
        
        _buildMenuSection('고객센터', [
          _buildMenuItem(
            icon: Icons.help_outline,
            title: '자주 묻는 질문',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.contact_support_outlined,
            title: '문의하기',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.announcement_outlined,
            title: '공지사항',
            onTap: () {},
          ),
        ]),
        
        const SizedBox(height: AppConstants.largePadding),
        
        _buildMenuSection('설정', [
          _buildMenuItem(
            icon: Icons.person_outline,
            title: '개인정보 수정',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.notifications_outlined,
            title: '알림 설정',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.security,
            title: '보안 설정',
            onTap: () {},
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
            child: Text(
              '로그아웃',
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGuestServiceItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.smallRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.smallPadding),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[600]),
            const SizedBox(width: AppConstants.defaultPadding),
            Text(
              title,
              style: const TextStyle(fontSize: 14),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.smallPadding),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: AppConstants.smallPadding),
          Text(
            text,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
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
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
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
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            trailing ?? Icon(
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
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('로그아웃되었습니다')),
                );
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
}