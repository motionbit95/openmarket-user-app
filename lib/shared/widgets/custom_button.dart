import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

class CustomButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;
  final ButtonType type;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;

  const CustomButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.type = ButtonType.elevated,
    this.width,
    this.height,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final buttonChild = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                type == ButtonType.elevated 
                    ? Colors.white 
                    : Theme.of(context).primaryColor,
              ),
            ),
          )
        : child;

    final buttonStyle = _getButtonStyle(context);

    Widget button;
    
    switch (type) {
      case ButtonType.elevated:
        button = ElevatedButton(
          onPressed: onPressed,
          style: buttonStyle,
          child: buttonChild,
        );
        break;
      case ButtonType.outlined:
        button = OutlinedButton(
          onPressed: onPressed,
          style: buttonStyle,
          child: buttonChild,
        );
        break;
      case ButtonType.text:
        button = TextButton(
          onPressed: onPressed,
          style: buttonStyle,
          child: buttonChild,
        );
        break;
    }

    if (width != null) {
      button = SizedBox(
        width: width,
        height: height ?? 56,
        child: button,
      );
    }

    return button;
  }

  ButtonStyle _getButtonStyle(BuildContext context) {
    final baseStyle = ButtonStyle(
      padding: WidgetStateProperty.all(
        padding ?? const EdgeInsets.symmetric(
          horizontal: AppConstants.largePadding,
          vertical: AppConstants.defaultPadding,
        ),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        ),
      ),
      minimumSize: WidgetStateProperty.all(
        Size(double.infinity, height ?? 56),
      ),
    );

    switch (type) {
      case ButtonType.elevated:
        return baseStyle.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return Colors.grey[300];
            }
            return Theme.of(context).primaryColor;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return Colors.grey[600];
            }
            return Colors.white;
          }),
          elevation: WidgetStateProperty.all(2),
        );
      
      case ButtonType.outlined:
        return baseStyle.copyWith(
          backgroundColor: WidgetStateProperty.all(Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return Colors.grey[400];
            }
            return Theme.of(context).primaryColor;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return BorderSide(color: Colors.grey[300]!);
            }
            return BorderSide(color: Theme.of(context).primaryColor);
          }),
        );
      
      case ButtonType.text:
        return baseStyle.copyWith(
          backgroundColor: WidgetStateProperty.all(Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return Colors.grey[400];
            }
            return Theme.of(context).primaryColor;
          }),
        );
    }
  }
}

enum ButtonType {
  elevated,
  outlined,
  text,
}