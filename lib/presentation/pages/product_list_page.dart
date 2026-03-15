import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../manager/product_provider.dart';
import '../utils/app_styles.dart';
import '../utils/responsive.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/page_header.dart';
import 'product_form_page.dart';
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../domain/entities/product.dart';
import '../../core/util/app_constants.dart';
import 'dart:typed_data';

class ProductListPage extends ConsumerWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const ProductListPage({super.key, required this.scaffoldKey});

  Future<Uint8List> _generatePdf(List<Product> products) {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Laporan Stok Produk',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: [
                  'ID',
                  'Nama Produk',
                  'Harga Beli',
                  'Harga Jual',
                  'Stok',
                ],
                data: products
                    .map(
                      (p) => [
                        p.id.toString(),
                        p.name,
                        '${AppConstants.defaultCurrency} ${p.costPrice.toStringAsFixed(0)}',
                        '${AppConstants.defaultCurrency} ${p.sellingPrice.toStringAsFixed(0)}',
                        p.stock.toString(),
                      ],
                    )
                    .toList(),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsyncValue = ref.watch(productNotifierProvider);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.isMobile(context)
            ? AppStyles.spacingMd
            : AppStyles.spacingLg,
        vertical: AppStyles.spacingMd,
      ),
      child: Column(
        children: [
          PageHeader(
            title: 'Daftar Produk',
            scaffoldKey: scaffoldKey,
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.picture_as_pdf_rounded,
                  color: AppStyles.gray600,
                ),
                onPressed: () async {
                  productAsyncValue.whenData((products) async {
                    await Printing.sharePdf(
                      bytes: await _generatePdf(products),
                    );
                  });
                },
                tooltip: 'Export ke PDF',
              ),
              const SizedBox(width: 4),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ProductFormPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(
                  Responsive.isMobile(context) ? 'Tambah' : 'Tambah Produk',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppStyles.spacingMd,
                    vertical: AppStyles.spacingSm,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppStyles.spacingMd),
          Expanded(
            child: productAsyncValue.when(
              data: (products) {
                if (products.isEmpty) {
                  return const Center(
                    child: Text(
                      'Tidak ada produk. Tambahkan satu!',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppStyles.gray500,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppStyles.spacingSm,
                      ),
                      child: DashboardCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (product.imagePath != null &&
                                product.imagePath!.isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppStyles.spacingSm,
                                ),
                                child: Image.file(
                                  File(product.imagePath!),
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: AppStyles.gray100,
                                      borderRadius: BorderRadius.circular(
                                        AppStyles.spacingSm,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.broken_image_rounded,
                                      color: AppStyles.gray400,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppStyles.gray100,
                                  borderRadius: BorderRadius.circular(
                                    AppStyles.spacingSm,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.image_rounded,
                                  size: 40,
                                  color: AppStyles.gray400,
                                ),
                              ),
                            const SizedBox(width: AppStyles.spacingMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppStyles.gray800,
                                    ),
                                  ),
                                  const SizedBox(height: AppStyles.spacingXs),
                                  Text(
                                    'Harga Jual: ${AppConstants.defaultCurrency} ${product.sellingPrice.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppStyles.gray600,
                                    ),
                                  ),
                                  Text(
                                    'Harga Beli: ${AppConstants.defaultCurrency} ${product.costPrice.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppStyles.gray600,
                                    ),
                                  ),
                                  Text(
                                    'Stok: ${product.stock}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppStyles.gray600,
                                    ),
                                  ),
                                  if (product.expiredDate != null &&
                                      product.expiredDate!.isNotEmpty)
                                    Text(
                                      'Expired: ${product.expiredDate}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppStyles.gray600,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_rounded,
                                    color: AppStyles.infoColor,
                                    size: 22,
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ProductFormPage(product: product),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_rounded,
                                    color: AppStyles.dangerColor,
                                    size: 22,
                                  ),
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        title: Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: AppStyles.dangerColor.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Icon(
                                                Icons.delete_outline_rounded,
                                                color: AppStyles.dangerColor,
                                                size: 24,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            const Text(
                                              'Hapus Produk',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: AppStyles.gray800,
                                              ),
                                            ),
                                          ],
                                        ),
                                        content: Text(
                                          'Anda yakin ingin menghapus "${product.name}"? Tindakan ini tidak dapat dibatalkan.',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: AppStyles.gray600,
                                          ),
                                        ),
                                        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                        actions: [
                                          OutlinedButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(false),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: AppStyles.gray700,
                                              side: const BorderSide(color: AppStyles.gray300),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 20,
                                                vertical: 12,
                                              ),
                                            ),
                                            child: const Text('Batal'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(true),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppStyles.dangerColor,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 20,
                                                vertical: 12,
                                              ),
                                            ),
                                            child: const Text('Hapus'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true && product.id != null) {
                                      ref
                                          .read(
                                              productNotifierProvider.notifier)
                                          .removeProduct(product.id!);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Row(
                                              children: [
                                                const Icon(Icons.check_circle_rounded, color: Colors.white),
                                                const SizedBox(width: 8),
                                                Text('${product.name} berhasil dihapus'),
                                              ],
                                            ),
                                            backgroundColor: AppStyles.successColor,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            margin: const EdgeInsets.all(AppStyles.spacingMd),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (err, stack) =>
                  Center(child: Text('Error: ${err.toString()}')),
            ),
          ),
        ],
      ),
    );
  }
}
