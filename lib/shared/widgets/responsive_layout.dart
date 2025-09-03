import 'package:flutter/material.dart';

const double _kMobileBreakpoint = 768.0;
const double _kMaxMobileWidth = 480.0;

/// 반응형 레이아웃을 위한 컨테이너
/// 데스크톱에서는 최대 너비를 제한하고 가운데 정렬
/// 모바일에서는 전체 너비 사용
class ResponsiveLayout extends StatelessWidget {
  final Widget child;

  const ResponsiveLayout({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > _kMobileBreakpoint) {
          // 데스크톱: 최대 너비만 제한, 높이는 자유롭게, 상단 정렬
          return Container(
            width: double.infinity,
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                constraints: const BoxConstraints(
                  maxWidth: _kMaxMobileWidth,
                ),
                child: child,
              ),
            ),
          );
        } else {
          // 모바일: 전체 너비 사용
          return child;
        }
      },
    );
  }
}

/// 반응형 AppBar
class ResponsiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Color? backgroundColor;
  final double? elevation;
  final double? scrolledUnderElevation;
  final Color? surfaceTintColor;
  final bool centerTitle;

  const ResponsiveAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.backgroundColor,
    this.elevation,
    this.scrolledUnderElevation,
    this.surfaceTintColor,
    this.centerTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      child: AppBar(
        title: title,
        actions: actions,
        leading: leading,
        automaticallyImplyLeading: automaticallyImplyLeading,
        backgroundColor: backgroundColor,
        elevation: elevation,
        scrolledUnderElevation: scrolledUnderElevation,
        surfaceTintColor: surfaceTintColor,
        centerTitle: centerTitle,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// 반응형 Scaffold
class ResponsiveScaffold extends StatelessWidget {
  final Widget? body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Color? backgroundColor;
  final Widget? drawer;
  final Widget? endDrawer;

  const ResponsiveScaffold({
    super.key,
    this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.backgroundColor,
    this.drawer,
    this.endDrawer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: body != null ? ResponsiveLayout(child: body!) : null,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      backgroundColor: backgroundColor,
      drawer: drawer,
      endDrawer: endDrawer,
    );
  }
}