import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable text field that matches the existing app style.
///
/// The default appearance matches the dark text fields used on the
/// student screen (dark fill, white text, rounded corners).
///
/// When [validator] is provided, a [TextFormField] is used instead
/// of [TextField] so that form validation works out of the box.
class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final TextInputType keyboardType;
  final TextAlign textAlign;
  final double fontSize;
  final Color fillColor;
  final Color textColor;
  final Color hintColor;
  final double borderRadius;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const CustomTextField({
    super.key,
    this.controller,
    this.hintText = '',
    this.keyboardType = TextInputType.text,
    this.textAlign = TextAlign.start,
    this.fontSize = 16,
    this.fillColor = Colors.black45,
    this.textColor = Colors.white,
    this.hintColor = Colors.white30,
    this.borderRadius = 12,
    this.obscureText = false,
    this.onChanged,
    this.maxLength,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: hintColor),
      filled: true,
      fillColor: fillColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );

    final style = TextStyle(color: textColor, fontSize: fontSize);

    // Use TextFormField when a validator is provided so that
    // Form-based validation works. Otherwise keep plain TextField
    // to preserve existing behaviour.
    if (validator != null) {
      return TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textAlign: textAlign,
        obscureText: obscureText,
        onChanged: onChanged,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        validator: validator,
        style: style,
        decoration: decoration,
      );
    }

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textAlign: textAlign,
      obscureText: obscureText,
      onChanged: onChanged,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      style: style,
      decoration: decoration,
    );
  }
}