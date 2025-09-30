import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';
import '../../../../config/colors/app_colors.dart';

class AuthButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final bool isGoogle;

  const AuthButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.isGoogle = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48, // Fixed height for consistency
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isGoogle ? AppColors.cardColor : Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          side: isGoogle ? const BorderSide(color: AppColors.primary) : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isGoogle
            ? Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Brand(Brands.google),
            const SizedBox(width: 12),
            Text(text),
          ],
        )
            : Text(
          text.toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
