import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class CartAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int itemCount;
  final int selectedCount;
  final VoidCallback onSelectAll;
  final VoidCallback? onDeleteSelected;
  final bool isAllSelected;

  const CartAppBar({
    super.key,
    required this.itemCount,
    required this.selectedCount,
    required this.onSelectAll,
    required this.isAllSelected,
    this.onDeleteSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.backgroundColor,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      title: Row(
        children: [
          const Text(
            '장바구니',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          if (itemCount > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$itemCount',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      actions: itemCount > 0
          ? [
              // 전체 선택/해제 버튼
              TextButton.icon(
                onPressed: onSelectAll,
                icon: Icon(
                  isAllSelected ? Icons.check_box : Icons.check_box_outline_blank,
                  size: 20,
                  color: isAllSelected 
                      ? Theme.of(context).primaryColor 
                      : AppTheme.textSecondary,
                ),
                label: Text(
                  isAllSelected ? '전체해제' : '전체선택',
                  style: TextStyle(
                    color: isAllSelected 
                        ? Theme.of(context).primaryColor 
                        : AppTheme.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              
              // 선택 삭제 버튼
              if (onDeleteSelected != null)
                IconButton(
                  onPressed: onDeleteSelected,
                  icon: Icon(
                    Icons.delete_outline,
                    color: selectedCount > 0 
                        ? Theme.of(context).colorScheme.error 
                        : AppTheme.textLight,
                  ),
                  tooltip: '선택삭제',
                ),
            ]
          : null,
      bottom: itemCount > 0 && selectedCount > 0
          ? PreferredSize(
              preferredSize: const Size.fromHeight(40),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: Text(
                  '$selectedCount개 상품 선택됨',
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : null,
    );
  }

  @override
  Size get preferredSize {
    double height = kToolbarHeight;
    if (itemCount > 0 && selectedCount > 0) {
      height += 40; // bottom 높이 추가
    }
    return Size.fromHeight(height);
  }
}