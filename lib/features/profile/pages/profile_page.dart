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
        
        // Profile Icon with gradient
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.surfaceContainerHighest,
                Theme.of(context).colorScheme.surface,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 60,
            color: Theme.of(context).primaryColor.withValues(alpha: 0.7),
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
        
        // Guest Features with modern design
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.surface,
                Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.touch_app,
                      size: 20,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '로그인 없이도 둘러보세요!',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              _buildGuestServiceItem(
                icon: Icons.search_rounded,
                title: '상품 검색하기',
                subtitle: '원하는 상품을 쉽게 찾아보세요',
                onTap: () => context.go('/search'),
              ),
              const SizedBox(height: 8),
              _buildGuestServiceItem(
                icon: Icons.category_rounded,
                title: '카테고리 둘러보기',
                subtitle: '다양한 카테고리별 상품 구경하기',
                onTap: () => context.go('/category'),
              ),
              const SizedBox(height: 8),
              _buildGuestServiceItem(
                icon: Icons.shopping_bag_outlined,
                title: '인기 상품 보기',
                subtitle: '지금 가장 핫한 상품들을 확인해보세요',
                onTap: () => context.go('/'),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AppConstants.largePadding),
        
        // Benefits of Login with modern premium design
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).primaryColor.withValues(alpha: 0.08),
                Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.06),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.star_rounded,
                      color: Theme.of(context).primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '회원 특별 혜택',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        Text(
                          '지금 가입하고 더 많은 혜택을 누려보세요!',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              _buildBenefitItem('🛒', '장바구니 & 주문관리', '언제든지 쉽게 주문 내역을 확인하세요'),
              _buildBenefitItem('💝', '찜하기 & 알림', '관심 상품의 할인 소식을 놓치지 마세요'),
              _buildBenefitItem('🎉', '회원 전용 혜택', '쿠폰, 적립금, 특가 상품까지!'),
              _buildBenefitItem('✨', 'AI 맞춤 추천', '나만을 위한 개인화된 상품 추천'),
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
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Builder(
      builder: (BuildContext context) {
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon, 
                    size: 20, 
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBenefitItem(String emoji, String title, String description) {
    return Builder(
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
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