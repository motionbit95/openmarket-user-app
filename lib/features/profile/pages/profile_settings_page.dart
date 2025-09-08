import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../core/theme/app_theme.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _marketingNotifications = false;
  bool _locationService = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '설정',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAccountSection(),
            const SizedBox(height: 24),
            _buildNotificationSection(),
            const SizedBox(height: 24),
            _buildPrivacySection(),
            const SizedBox(height: 24),
            _buildSupportSection(),
            const SizedBox(height: 24),
            _buildAboutSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountSection() {
    return _buildSection(
      title: '계정',
      icon: Icons.person_outline,
      children: [
        _buildMenuItem(
          icon: Icons.edit_outlined,
          title: '프로필 수정',
          subtitle: '이름, 이메일, 전화번호 변경',
          onTap: () {
            // TODO: Navigate to profile edit page
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('프로필 수정 기능은 준비 중입니다.')),
            );
          },
        ),
        _buildMenuItem(
          icon: Icons.lock_outline,
          title: '비밀번호 변경',
          subtitle: '새로운 비밀번호로 변경',
          onTap: () {
            // TODO: Navigate to password change page
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('비밀번호 변경 기능은 준비 중입니다.')),
            );
          },
        ),
        _buildMenuItem(
          icon: Icons.location_on_outlined,
          title: '배송지 관리',
          subtitle: '배송 주소 추가 및 관리',
          onTap: () {
            // TODO: Navigate to address management page
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('배송지 관리 기능은 준비 중입니다.')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildNotificationSection() {
    return _buildSection(
      title: '알림',
      icon: Icons.notifications_outlined,
      children: [
        _buildSwitchItem(
          icon: Icons.push_pin_outlined,
          title: '푸시 알림',
          subtitle: '주문, 배송 등 중요한 알림',
          value: _pushNotifications,
          onChanged: (value) {
            setState(() {
              _pushNotifications = value;
            });
          },
        ),
        _buildSwitchItem(
          icon: Icons.email_outlined,
          title: '이메일 알림',
          subtitle: '주요 알림을 이메일로 받기',
          value: _emailNotifications,
          onChanged: (value) {
            setState(() {
              _emailNotifications = value;
            });
          },
        ),
        _buildSwitchItem(
          icon: Icons.campaign_outlined,
          title: '마케팅 알림',
          subtitle: '할인, 이벤트 등 마케팅 정보',
          value: _marketingNotifications,
          onChanged: (value) {
            setState(() {
              _marketingNotifications = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildPrivacySection() {
    return _buildSection(
      title: '개인정보 및 보안',
      icon: Icons.privacy_tip_outlined,
      children: [
        _buildSwitchItem(
          icon: Icons.location_searching,
          title: '위치 서비스',
          subtitle: '근처 매장 및 배송 정보 제공',
          value: _locationService,
          onChanged: (value) {
            setState(() {
              _locationService = value;
            });
          },
        ),
        _buildMenuItem(
          icon: Icons.download_outlined,
          title: '내 정보 다운로드',
          subtitle: '개인정보 및 활동 내역 다운로드',
          onTap: () {
            // TODO: Implement data download
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('데이터 다운로드 기능은 준비 중입니다.')),
            );
          },
        ),
        _buildMenuItem(
          icon: Icons.delete_outline,
          title: '계정 삭제',
          subtitle: '계정 및 모든 데이터 영구 삭제',
          onTap: () {
            _showAccountDeleteDialog();
          },
          isDestructive: true,
        ),
      ],
    );
  }

  Widget _buildSupportSection() {
    return _buildSection(
      title: '고객지원',
      icon: Icons.support_agent_outlined,
      children: [
        _buildMenuItem(
          icon: Icons.help_outline,
          title: '자주 묻는 질문',
          subtitle: 'FAQ 및 도움말',
          onTap: () {
            context.push('/profile/faq');
          },
        ),
        _buildMenuItem(
          icon: Icons.chat_bubble_outline,
          title: '1:1 문의',
          subtitle: '직접 문의하기',
          onTap: () {
            context.push('/profile/inquiry');
          },
        ),
        _buildMenuItem(
          icon: Icons.phone_outlined,
          title: '고객센터',
          subtitle: '1588-0000 (평일 09:00~18:00)',
          onTap: () {
            // TODO: Implement call functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('전화 걸기 기능은 준비 중입니다.')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return _buildSection(
      title: '앱 정보',
      icon: Icons.info_outline,
      children: [
        _buildMenuItem(
          icon: Icons.description_outlined,
          title: '약관 및 정책',
          subtitle: '서비스 이용약관, 개인정보처리방침',
          onTap: () {
            context.push('/profile/terms');
          },
        ),
        _buildMenuItem(
          icon: Icons.update_outlined,
          title: '앱 버전',
          subtitle: 'v1.0.0 (최신 버전)',
          onTap: () {
            // TODO: Check for updates
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('최신 버전을 사용 중입니다.')),
            );
          },
        ),
        _buildMenuItem(
          icon: Icons.star_outline,
          title: '앱 평가하기',
          subtitle: '스토어에서 평가 및 리뷰 작성',
          onTap: () {
            // TODO: Open app store
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('앱 스토어로 이동 기능은 준비 중입니다.')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: children
                .expand((child) => [
                      child,
                      if (child != children.last) const Divider(height: 1),
                    ])
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : AppTheme.primaryColor,
        size: 24,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: isDestructive ? Colors.red : null,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.grey[600],
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey[400],
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    );
  }

  Widget _buildSwitchItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: AppTheme.primaryColor,
        size: 24,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.grey[600],
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.primaryColor,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    );
  }

  void _showAccountDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('계정 삭제'),
        content: const Text(
          '계정을 삭제하면 다음과 같은 데이터가 영구적으로 삭제됩니다:\n\n'
          '• 개인정보 및 프로필\n'
          '• 주문 내역\n'
          '• 관심상품 목록\n'
          '• 문의 내역\n\n'
          '이 작업은 되돌릴 수 없습니다.\n정말로 계정을 삭제하시겠습니까?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement account deletion
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('계정 삭제 기능은 준비 중입니다.'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text(
              '삭제',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}