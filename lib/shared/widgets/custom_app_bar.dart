import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final Widget? leading;
  final bool centerTitle;
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.onBackPressed,
    this.actions,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.leading,
    this.centerTitle = true,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppTheme.surfaceColor,
      foregroundColor: foregroundColor ?? AppTheme.textPrimary,
      elevation: elevation ?? 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      centerTitle: centerTitle,
      leading: leading ?? (showBackButton 
        ? IconButton(
            icon: Icon(
              Icons.arrow_back_ios,
              color: foregroundColor ?? AppTheme.textPrimary,
            ),
            onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
          )
        : null
      ),
      title: Text(
        title,
        style: AppTheme.headlineSmall.copyWith(
          fontWeight: FontWeight.w700,
          color: foregroundColor ?? AppTheme.textPrimary,
        ),
      ),
      actions: actions,
      bottom: bottom,
      shape: const Border(
        bottom: BorderSide(
          color: AppTheme.dividerColor,
          width: 0.5,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
    kToolbarHeight + (bottom?.preferredSize.height ?? 0),
  );
}