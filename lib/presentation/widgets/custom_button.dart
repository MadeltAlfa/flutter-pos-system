import 'package:flutter/material.dart';
import '../utils/app_styles.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final ButtonStyle? style;
  final bool isLoading;
  final Widget? icon;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.style,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: style ?? AppStyles.primaryButton,
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
              width: AppStyles.spacingMd,
              height: AppStyles.spacingMd,
              child: CircularProgressIndicator(
                color:
                    AppStyles.primaryColor, // Warna disesuaikan dengan tombol
                strokeWidth: 2,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[icon!, AppStyles.horizontalSpacingSm],
                Text(text, style: AppStyles.buttonText),
              ],
            ),
    );
  }
}
