import 'package:flutter/material.dart';

/// Reusable elevated button that matches the existing app style.
///
/// Use this widget to avoid duplicating button styling across screens.
/// The default appearance matches the blue buttons used on the role
/// selection screen.
class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;
  final FontWeight fontWeight;
  final EdgeInsetsGeometry? padding;
  final Size? minimumSize;
  final double borderRadius;
  final double elevation;
  final Color? shadowColor;
  final bool isLoading;
  final Widget? icon;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = const Color(0xFF2196F3),
    this.textColor = Colors.white,
    this.fontSize = 18,
    this.fontWeight = FontWeight.w600,
    this.padding,
    this.minimumSize,
    this.borderRadius = 12,
    this.elevation = 10,
    this.shadowColor,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      minimumSize: minimumSize,
      padding: padding,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      shadowColor: shadowColor,
      elevation: elevation,
    );

    final child = isLoading
        ? const CircularProgressIndicator(color: Colors.white)
        : Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: fontWeight,
              color: textColor,
            ),
          );

    if (icon != null && !isLoading) {
      return ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: buttonStyle,
        icon: icon!,
        label: child,
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: buttonStyle,
      child: child,
    );
  }
}