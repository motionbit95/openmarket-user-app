import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navigation/app_router.dart';
import 'responsive_layout.dart';

class MainLayout extends ConsumerStatefulWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  @override
  ConsumerState<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout> {
  final int _selectedIndex = 0;

  // Bottom navigation items
  static const List<_BottomNavItem> _navItems = [
    _BottomNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: '홈',
      route: AppRoutes.home,
    ),
    _BottomNavItem(
      icon: Icons.category_outlined,
      activeIcon: Icons.category,
      label: '카테고리',
      route: AppRoutes.category,
    ),
    _BottomNavItem(
      icon: Icons.search_outlined,
      activeIcon: Icons.search,
      label: '검색',
      route: AppRoutes.search,
    ),
    _BottomNavItem(
      icon: Icons.notifications_outlined,
      activeIcon: Icons.notifications,
      label: '알림',
      route: AppRoutes.notifications,
    ),
    _BottomNavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: '마이페이지',
      route: AppRoutes.profile,
    ),
  ];

  void _onItemTapped(int index) {
    if (index >= 0 && index < _navItems.length) {
      final route = _navItems[index].route;
      final currentLocation = GoRouterState.of(context).uri.path;

      // 홈 경로는 항상 이동 허용
      if (route == '/') {
        context.go(route);
        return;
      }

      // 현재 경로와 다른 경우에만 이동
      if (currentLocation != route && !currentLocation.startsWith(route)) {
        context.go(route);
      }
    }
  }

  int _getCurrentIndex(String location) {
    // 정확한 매칭을 먼저 시도
    for (int i = 0; i < _navItems.length; i++) {
      if (location == _navItems[i].route) {
        return i;
      }
    }

    // 부분 매칭으로 시도 (하위 경로 포함)
    for (int i = 0; i < _navItems.length; i++) {
      final route = _navItems[i].route;
      if (route != '/' && location.startsWith(route)) {
        return i;
      }
    }

    // 홈 경로 특별 처리 ('/'는 다른 경로에 포함될 수 있으므로)
    if (location == '/' || location == '/home') {
      return 0;
    }

    return 0; // Default to home
  }

  @override
  Widget build(BuildContext context) {
    final currentLocation = GoRouterState.of(context).uri.path;
    final currentIndex = _getCurrentIndex(currentLocation);

    return ResponsiveScaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: currentIndex,
          onTap: _onItemTapped,
          elevation: 0,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          selectedItemColor: Theme.of(context).primaryColor,
          unselectedItemColor: Colors.grey[600],
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: _navItems
              .map(
                (item) => BottomNavigationBarItem(
                  icon: Icon(item.icon),
                  activeIcon: Icon(item.activeIcon),
                  label: item.label,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _BottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;

  const _BottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
  });
}
