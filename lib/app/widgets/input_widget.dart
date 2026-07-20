import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class InputWidget extends StatelessWidget {
  final String hint;
  final IconData? icon;
  final bool obscureText;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final TextInputType? typeKeyboard;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;

  /// VALIDATOR
  final String? Function(String?)? validator;

  const InputWidget({
    super.key,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.onTap,
    this.controller,
    this.validator,
    this.typeKeyboard,
    this.inputFormatters,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: TextFormField(
        keyboardType: typeKeyboard,
        inputFormatters: inputFormatters,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        controller: controller,
        obscureText: obscureText,
        validator: validator,
        style: const TextStyle(fontFamily: "Poppins", fontSize: 15),
        decoration: InputDecoration(
          errorText: errorText,
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: "Poppins",
            fontSize: 14,
            color: Color(0xFF9CA3AF),
          ),

          /// ICON KIRI
          prefixIcon: icon != null
              ? Padding(
                  padding: const EdgeInsets.only(left: 18, right: 12),
                  child: FaIcon(icon, color: const Color(0xFF6B7280), size: 20),
                )
              : null,
          prefixIconConstraints: const BoxConstraints(minWidth: 60),

          /// ICON KANAN PASSWORD
          suffixIcon: onTap != null
              ? IconButton(
                  onPressed: onTap,
                  icon: FaIcon(
                    obscureText
                        ? FontAwesomeIcons.eye
                        : FontAwesomeIcons.eyeSlash,
                    color: const Color(0xFF6B7280),
                    size: 22,
                  ),
                )
              : null,

          filled: true,
          fillColor: Colors.white,

          contentPadding: const EdgeInsets.symmetric(vertical: 18),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDADDE5)),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDADDE5)),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF0A2A7A), width: 1.5),
          ),

          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.red),
          ),

          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
        ),
      ),
    );
  }
}
