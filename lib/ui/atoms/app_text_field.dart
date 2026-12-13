import 'package:flutter/material.dart';

/// Átomo "Campo de texto" de Figma. El borde outlined sale del tema.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.helper,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.suffixIcon,
    this.autofillHints,
    this.autocorrect = true,
    this.enableSuggestions = true,
  });

  final Iterable<String>? autofillHints;
  final bool autocorrect;
  final bool enableSuggestions;
  final Widget? suffixIcon;
  final String label;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final String? helper;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofillHints: autofillHints,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      validator: validator,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        suffixIcon: suffixIcon,
      ),
    );
  }
}
