import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/custom_app_bar.dart';

class ProfileMainPage extends StatelessWidget {
  const ProfileMainPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 강제로 라이트 모드 적용
    return Theme(
      data: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
        primaryColor: AppTheme.primaryColor,
        colorScheme: ThemeData.light().colorScheme.copyWith(
          primary: AppTheme.primaryColor,
          secondary: AppTheme.primaryColor,
          background: const Color(0xFFF7F7F7),
          surface: Colors.white,
          onSurface: Colors.black,
          onBackground: Colors.black,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
        ),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: Colors.black,
          displayColor: Colors.black,
        ),
      ),
      child: Scaffold(
        appBar: CustomAppBar(title: '마이페이지', showBackButton: false),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildUserInfoSection(context),
              const SizedBox(height: 24),
              _buildMenuSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfoSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppTheme.primaryColor,
            child: const Icon(Icons.person, size: 36, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '사용자님',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'user@example.com',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // TODO: Navigate to profile edit page
            },
            icon: const Icon(Icons.edit_outlined, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '쇼핑 메뉴',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildMenuItem(
                context,
                icon: Icons.favorite_outline,
                title: '관심상품',
                subtitle: '찜한 상품을 확인하세요',
                onTap: () => context.push('/profile/wishlist'),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                context,
                icon: Icons.shopping_bag_outlined,
                title: '주문/배송',
                subtitle: '주문 내역과 배송 상태를 확인하세요',
                onTap: () => context.push('/profile/orders'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '고객지원',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildMenuItem(
                context,
                icon: Icons.campaign_outlined,
                title: '공지사항',
                subtitle: '새로운 소식을 확인하세요',
                onTap: () => context.push('/profile/notices'),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                context,
                icon: Icons.help_outline,
                title: '자주 묻는 질문',
                subtitle: 'FAQ 및 도움말을 확인하세요',
                onTap: () => context.push('/profile/faq'),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                context,
                icon: Icons.support_agent_outlined,
                title: '1:1 문의',
                subtitle: '궁금한 것이 있으면 문의해주세요',
                onTap: () => context.push('/profile/inquiry'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '설정 및 정보',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildMenuItem(
                context,
                icon: Icons.description_outlined,
                title: '약관 및 정책',
                subtitle: '서비스 이용약관, 개인정보처리방침',
                onTap: () => context.push('/profile/terms'),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                context,
                icon: Icons.settings_outlined,
                title: '설정',
                subtitle: '알림, 개인정보 등 앱 설정',
                onTap: () => context.push('/profile/settings'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _buildMenuItem(
            context,
            icon: Icons.logout,
            title: '로그아웃',
            subtitle: '',
            showArrow: false,
            onTap: () {
              _showLogoutDialog(context);
            },
            titleColor: Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool showArrow = true,
    Color? titleColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: titleColor ?? AppTheme.primaryColor, size: 24),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: titleColor ?? Colors.black,
        ),
      ),
      subtitle: subtitle.isNotEmpty
          ? Text(
              subtitle,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
            )
          : null,
      trailing: showArrow
          ? Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400])
          : null,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Theme(
        data: ThemeData.light(),
        child: AlertDialog(
          title: const Text('로그아웃', style: TextStyle(color: Colors.black)),
          content: const Text(
            '정말 로그아웃 하시겠습니까?',
            style: TextStyle(color: Colors.black),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소', style: TextStyle(color: Colors.black)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // TODO: Implement logout logic
              },
              child: const Text('로그아웃', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}
