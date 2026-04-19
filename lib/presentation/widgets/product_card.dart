import 'package:flutter/material.dart';
import '../../domain/entities/product.dart';
import '../utils/app_styles.dart';
import '../../core/util/app_constants.dart';
import 'product_image_view.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback?
  onTap; // Opsional: untuk aksi ketika card diklik (misal: add to cart)

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: AppStyles.elevationXs,
        shape: AppStyles.cardShape,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ProductImageView(
                imagePath: product.imagePath,
                width: double.infinity,
                fit: BoxFit.cover,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppStyles.spacingSm),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppStyles.spacingSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppStyles.subtitle2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  AppStyles.verticalSpacingXs,
                  Text(
                    '${AppConstants.defaultCurrency} ${product.sellingPrice.toStringAsFixed(0)}',
                    style: AppStyles.bodyText1.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppStyles.primaryColor,
                    ),
                  ),
                  Text(
                    'Stok: ${product.stock}',
                    style: AppStyles.bodyText2.copyWith(
                      color: AppStyles.gray600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
