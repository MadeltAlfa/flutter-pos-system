import 'dart:io';

import 'package:flutter/material.dart';

class ProductImageView extends StatelessWidget {
  static const String defaultAssetPath = 'assets/images/default_product.png';

  final String? imagePath;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Widget? errorFallback;

  const ProductImageView({
    super.key,
    this.imagePath,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.errorFallback,
  });

  bool get _hasLocalImage => imagePath != null && imagePath!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    Widget child;

    if (_hasLocalImage) {
      child = Image.file(
        File(imagePath!),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            errorFallback ??
            Image.asset(
              defaultAssetPath,
              width: width,
              height: height,
              fit: fit,
            ),
      );
    } else {
      child = Image.asset(
        defaultAssetPath,
        width: width,
        height: height,
        fit: fit,
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: child,
      );
    }

    return child;
  }
}
