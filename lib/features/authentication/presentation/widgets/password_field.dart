// lib/features/authentication/presentation/widgets/password_field.dart
import 'package:flutter/material.dart';
import '../../../../core/widgets/custom_text_field.dart';

class PasswordField extends StatefulWidget {
  final String label;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final String? hintText;

  const PasswordField({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.hintText,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    // Determine icon color based on theme brightness
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final Color iconColor = isDarkMode ? Colors.grey.shade300 : Colors.grey.shade600;

    return CustomTextField(
      label: widget.label,
      hintText: widget.hintText,
      controller: widget.controller,
      validator: widget.validator,
      obscureText: _obscureText,
      suffixIcon: IconButton(
        // Explicitly apply the calculated icon color
        icon: Icon(
          _obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: iconColor,
        ),
        onPressed: () => setState(() => _obscureText = !_obscureText),
      ),
    );
  }
}