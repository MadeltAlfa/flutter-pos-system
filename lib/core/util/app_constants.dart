class AppConstants {
  // Contoh konstanta, bisa diisi dengan API keys, base URLs, dll.
  static const String appName = 'POS UMKM';
  static const String defaultCurrency = 'Rp ';

  // Database constants
  static const String productsTable = 'products';
  static const String transactionsTable = 'transactions';
  static const String transactionItemsTable = 'transaction_items';

  // Waktu tunggu untuk request (jika ada API)
  static const Duration apiTimeout = Duration(seconds: 30);
}
