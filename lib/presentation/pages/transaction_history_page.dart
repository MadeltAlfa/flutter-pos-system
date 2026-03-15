import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../manager/transaction_provider.dart';
import '../utils/app_styles.dart';
import '../utils/responsive.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/page_header.dart';
import '../../core/util/app_constants.dart';
import '../../core/util/date_converter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../domain/entities/transaction.dart';
import 'dart:typed_data';

class TransactionHistoryPage extends ConsumerWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const TransactionHistoryPage({super.key, required this.scaffoldKey});

  Future<Uint8List> _generatePdf(List<Transaction> transactions) {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Laporan Riwayat Transaksi',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: [
                  'ID',
                  'Tanggal Waktu',
                  'Total Harga',
                  'Diskon',
                  'Total Profit',
                ],
                data: transactions
                    .map(
                      (t) => [
                        t.id.toString(),
                        DateConverter.formatDateTime(
                          DateTime.parse(t.dateTime),
                        ),
                        '${AppConstants.defaultCurrency} ${t.totalPrice.toStringAsFixed(0)}',
                        '${AppConstants.defaultCurrency} ${t.discountAmount.toStringAsFixed(0)}',
                        '${AppConstants.defaultCurrency} ${t.totalProfit.toStringAsFixed(0)}',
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
    final transactionsAsyncValue = ref.watch(transactionNotifierProvider);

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
            title: 'Riwayat Transaksi',
            scaffoldKey: scaffoldKey,
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.picture_as_pdf_rounded,
                  color: AppStyles.gray600,
                ),
                onPressed: () async {
                  transactionsAsyncValue.whenData((transactions) async {
                    await Printing.sharePdf(
                      bytes: await _generatePdf(transactions),
                    );
                  });
                },
                tooltip: 'Export ke PDF',
              ),
            ],
          ),
          const SizedBox(height: AppStyles.spacingMd),
          Expanded(
            child: transactionsAsyncValue.when(
              data: (transactions) {
                if (transactions.isEmpty) {
                  return const Center(
                    child: Text(
                      'Tidak ada riwayat transaksi.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppStyles.gray500,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    final transactionDateTime =
                        DateTime.parse(transaction.dateTime);
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppStyles.spacingSm,
                      ),
                      child: DashboardCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Transaksi #${transaction.id}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppStyles.gray700,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        AppStyles.successColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    DateConverter.formatDate(
                                        transactionDateTime),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppStyles.successColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppStyles.spacingXs),
                            Text(
                              'Waktu: ${DateConverter.formatTime(transactionDateTime)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppStyles.gray500,
                              ),
                            ),
                            const SizedBox(height: AppStyles.spacingSm),
                            _buildInfoRow(
                              'Total Harga',
                              '${AppConstants.defaultCurrency} ${transaction.totalPrice.toStringAsFixed(0)}',
                              AppStyles.primaryColor,
                            ),
                            const SizedBox(height: 4),
                            _buildInfoRow(
                              'Diskon',
                              '${AppConstants.defaultCurrency} ${transaction.discountAmount.toStringAsFixed(0)}',
                              AppStyles.dangerColor,
                            ),
                            const SizedBox(height: 4),
                            _buildInfoRow(
                              'Profit',
                              '${AppConstants.defaultCurrency} ${transaction.totalProfit.toStringAsFixed(0)}',
                              AppStyles.successColor,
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

  Widget _buildInfoRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppStyles.gray600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
