import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class CustomTextInput extends StatelessWidget {
  final String hintText;
  final EdgeInsets padding;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType keyboardType;

  const CustomTextInput({
    Key? key,
    required this.hintText,
    this.controller,
    this.padding = const EdgeInsets.only(left: 40),
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: const ShapeDecoration(
        color: AppColors.placeholderBg,
        shape: StadiumBorder(),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: const TextStyle(color: AppColors.placeholder),
          contentPadding: padding,
        ),
      ),
    );
  }
}
