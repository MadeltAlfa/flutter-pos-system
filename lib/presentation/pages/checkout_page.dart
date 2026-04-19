import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_item.dart';
import '../../core/util/currency_input_formatter.dart';
import '../manager/product_provider.dart';
import '../manager/transaction_provider.dart';
import '../utils/app_styles.dart';
import '../utils/responsive.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/page_header.dart';
import '../../core/util/app_constants.dart';
import '../../core/util/date_converter.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/product_image_view.dart';
import '../../core/usecases/usecase.dart';
import 'package:equatable/equatable.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const CheckoutPage({super.key, required this.scaffoldKey});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final List<TransactionItemWithProduct> _cart = [];
  final TextEditingController _discountController = TextEditingController(
    text: '0',
  );
  final Map<int, TextEditingController> _negotiatedDiscountControllers = {};

  double get _subtotal {
    return _cart.fold(
      0.0,
      (sum, item) => sum + (item.soldPrice * item.quantity),
    );
  }

  double get _discountPercentage {
    return CurrencyInputFormatter.parseToDouble(_discountController.text);
  }

  double get _effectiveDiscountPercentage {
    return _discountPercentage.clamp(0.0, 100.0);
  }

  double get _discountAmount {
    return _subtotal * (_effectiveDiscountPercentage / 100);
  }

  double get _totalPrice => (_subtotal - _discountAmount).clamp(0.0, double.infinity);

  @override
  void dispose() {
    _discountController.dispose();
    for (final controller in _negotiatedDiscountControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addToCart(Product product) {
    setState(() {
      final existingItemIndex = _cart.indexWhere(
        (item) => item.product.id == product.id,
      );
      if (existingItemIndex != -1) {
        _cart[existingItemIndex] = _cart[existingItemIndex].copyWith(
          quantity: _cart[existingItemIndex].quantity + 1,
        );
      } else {
        _cart.add(
          TransactionItemWithProduct(
            product: product,
            soldPrice: product.sellingPrice,
            quantity: 1,
          ),
        );
      }

      final addedItem = _cart.firstWhere((item) => item.product.id == product.id);
      _syncNegotiatedDiscountController(addedItem);
    });
  }

  void _updateItemQuantity(TransactionItemWithProduct item, int newQuantity,
      {VoidCallback? onCartChanged}) {
    setState(() {
      if (newQuantity <= 0) {
        _cart.removeWhere((cartItem) => cartItem.product.id == item.product.id);
        _removeNegotiatedDiscountController(item);
      } else {
        final index = _cart.indexWhere(
          (cartItem) => cartItem.product.id == item.product.id,
        );
        if (index != -1) {
          _cart[index] = _cart[index].copyWith(quantity: newQuantity);
          _syncNegotiatedDiscountController(_cart[index]);
        }
      }
    });
    onCartChanged?.call();
  }

  void _updateItemNegotiatedDiscount(
    TransactionItemWithProduct item,
    double discountAmount, {
    VoidCallback? onCartChanged,
  }) {
    setState(() {
      final index = _cart.indexWhere(
        (cartItem) => cartItem.product.id == item.product.id,
      );
      if (index != -1) {
        final normalizedDiscount = discountAmount.clamp(
          0.0,
          item.originalUnitPrice,
        );
        _cart[index] = _cart[index].copyWith(
          soldPrice: item.originalUnitPrice - normalizedDiscount,
        );
        _syncNegotiatedDiscountController(_cart[index]);
      }
    });
    onCartChanged?.call();
  }

  int _controllerKeyForItem(TransactionItemWithProduct item) {
    return item.product.id ?? item.product.hashCode;
  }

  TextEditingController _getNegotiatedDiscountController(
    TransactionItemWithProduct item,
  ) {
    final key = _controllerKeyForItem(item);
    return _negotiatedDiscountControllers.putIfAbsent(
      key,
      () => TextEditingController(
        text: CurrencyInputFormatter.formatFromNumber(item.negotiatedDiscount),
      ),
    );
  }

  void _syncNegotiatedDiscountController(TransactionItemWithProduct item) {
    final controller = _getNegotiatedDiscountController(item);
    final formattedValue = CurrencyInputFormatter.formatFromNumber(
      item.negotiatedDiscount,
    );

    if (controller.text == formattedValue) return;

    controller.value = TextEditingValue(
      text: formattedValue,
      selection: TextSelection.collapsed(offset: formattedValue.length),
    );
  }

  void _removeNegotiatedDiscountController(TransactionItemWithProduct item) {
    final key = _controllerKeyForItem(item);
    final controller = _negotiatedDiscountControllers.remove(key);
    controller?.dispose();
  }

  Future<void> _processCheckout({bool isBottomSheet = false}) async {
    if (_cart.isEmpty) {
      _showThemedSnackbar('Keranjang belanja kosong!', AppStyles.dangerColor, Icons.warning_rounded);
      return;
    }

    final currentProducts = await ref
        .read(getAllProductsUseCaseProvider)(NoParams())
        .then((value) => value.fold((l) => [], (r) => r));

    for (var cartItem in _cart) {
      final productInDb = currentProducts.firstWhere(
        (p) => p.id == cartItem.product.id,
        orElse: () => throw Exception('Product not found'),
      );
      if (cartItem.quantity > productInDb.stock) {
        _showThemedSnackbar(
          'Stok ${cartItem.product.name} tidak cukup (${productInDb.stock} tersedia)',
          AppStyles.dangerColor,
          Icons.error_outline_rounded,
        );
        return;
      }
    }

    double totalProfit = 0.0;
    for (var cartItem in _cart) {
      final productInDb = currentProducts.firstWhere(
        (p) => p.id == cartItem.product.id,
      );
      totalProfit +=
          (cartItem.soldPrice - productInDb.costPrice) * cartItem.quantity;
    }
    totalProfit -= _discountAmount;

    final transaction = Transaction(
      totalPrice: _totalPrice,
      totalProfit: totalProfit,
      discountAmount: _discountAmount,
      dateTime: DateConverter.toIso8601String(DateTime.now()),
    );

    final transactionItems = _cart
        .map(
          (item) => TransactionItem(
            productId: item.product.id!,
            soldPrice: item.soldPrice,
            quantity: item.quantity,
            transactionId: 0,
          ),
        )
        .toList();

    final transactionNotifier = ref.read(transactionNotifierProvider.notifier);
    final success = await transactionNotifier.addTransaction(
      transaction,
      transactionItems,
    );

    if (success) {
      // Refresh product list to reflect stock changes
      ref.read(productNotifierProvider.notifier).fetchProducts();
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);
      final monthDate = DateTime(now.year, now.month, 1);

      ref.invalidate(dailySalesProvider(todayDate));
      ref.invalidate(monthlySalesProvider(monthDate));
      ref.invalidate(dailyProfitProvider(todayDate));
      ref.invalidate(monthlyProfitProvider(monthDate));
      ref.invalidate(weeklySalesProvider);
      ref.invalidate(monthlyProfitListProvider);

      setState(() {
        _cart.clear();
        _discountController.text = '0';
        for (final controller in _negotiatedDiscountControllers.values) {
          controller.dispose();
        }
        _negotiatedDiscountControllers.clear();
      });
      if (isBottomSheet && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      _showThemedSnackbar('Transaksi Berhasil!', AppStyles.successColor, Icons.check_circle_rounded);
    } else {
      _showThemedSnackbar('Transaksi Gagal. Coba lagi.', AppStyles.dangerColor, Icons.error_outline_rounded);
    }
  }

  void _showThemedSnackbar(String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(AppStyles.spacingMd),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsyncValue = ref.watch(productNotifierProvider);
    final isMobile = Responsive.isMobile(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppStyles.spacingMd : AppStyles.spacingLg,
        vertical: AppStyles.spacingMd,
      ),
      child: Column(
        children: [
          PageHeader(
            title: 'Checkout',
            scaffoldKey: widget.scaffoldKey,
          ),
          const SizedBox(height: AppStyles.spacingMd),
          Expanded(
            child: isMobile
                ? _buildMobileLayout(productsAsyncValue)
                : _buildDesktopLayout(productsAsyncValue),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(AsyncValue<List<Product>> productsAsyncValue) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product Grid
        Expanded(
          flex: 2,
          child: _buildProductGrid(productsAsyncValue),
        ),
        const SizedBox(width: AppStyles.spacingMd),
        // Cart Panel
        SizedBox(
          width: 350,
          child: _buildCartPanel(),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(AsyncValue<List<Product>> productsAsyncValue) {
    return Column(
      children: [
        Expanded(
          child: _buildProductGrid(productsAsyncValue),
        ),
        // Cart Summary Bar at bottom
        DashboardCard(
          padding: const EdgeInsets.all(AppStyles.spacingSm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_cart.length} item',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppStyles.gray500,
                    ),
                  ),
                  Text(
                    '${AppConstants.defaultCurrency} ${_totalPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppStyles.primaryColor,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () => _showCartBottomSheet(),
                    child: const Text('Lihat Keranjang'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _processCheckout,
                    child: const Text('Bayar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showCartBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.7,
              minChildSize: 0.3,
              maxChildSize: 0.9,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: const EdgeInsets.all(AppStyles.spacingMd),
                  child: _buildCartPanel(
                    scrollController: scrollController,
                    onCartChanged: () => setBottomSheetState(() {}),
                    isBottomSheet: true,
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildProductGrid(AsyncValue<List<Product>> productsAsyncValue) {
    return productsAsyncValue.when(
      data: (products) {
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: Responsive.isMobile(context)
                ? 2
                : Responsive.isTablet(context)
                    ? 3
                    : 4,
            crossAxisSpacing: AppStyles.spacingSm,
            mainAxisSpacing: AppStyles.spacingSm,
            childAspectRatio: 0.85,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return GestureDetector(
              onTap: () => _addToCart(product),
              child: DashboardCard(
                padding: EdgeInsets.zero,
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
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppStyles.gray700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${AppConstants.defaultCurrency} ${product.sellingPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppStyles.primaryColor,
                            ),
                          ),
                          Text(
                            'Stok: ${product.stock}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppStyles.gray500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) =>
          Center(child: Text('Error: ${err.toString()}')),
    );
  }

  Widget _buildCartPanel({
    ScrollController? scrollController,
    VoidCallback? onCartChanged,
    bool isBottomSheet = false,
  }) {
    return DashboardCard(
      child: Column(
        children: [
          const Text(
            'Keranjang Belanja',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppStyles.gray800,
            ),
          ),
          const SizedBox(height: AppStyles.spacingMd),
          Expanded(
            child: _cart.isEmpty
                ? const Center(
                    child: Text(
                      'Keranjang kosong',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppStyles.gray400,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    itemCount: _cart.length,
                    itemBuilder: (context, index) {
                      final item = _cart[index];
                      return Container(
                        margin: const EdgeInsets.only(
                          bottom: AppStyles.spacingSm,
                        ),
                        padding: const EdgeInsets.all(AppStyles.spacingSm),
                        decoration: BoxDecoration(
                          color: AppStyles.gray50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppStyles.gray700,
                                    ),
                                  ),
                                  Text(
                                    '${AppConstants.defaultCurrency} ${item.originalUnitPrice.toStringAsFixed(0)} x ${item.quantity}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppStyles.gray500,
                                    ),
                                  ),
                                  const SizedBox(height: AppStyles.spacingSm),
                                  CustomTextField(
                                    controller: _getNegotiatedDiscountController(item),
                                    labelText: 'Harga Nego',
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [CurrencyInputFormatter()],
                                    padding: EdgeInsets.zero,
                                    onChanged: (value) {
                                      final negotiatedDiscount =
                                          CurrencyInputFormatter.parseToDouble(
                                            value,
                                          );
                                      _updateItemNegotiatedDiscount(
                                        item,
                                        negotiatedDiscount,
                                        onCartChanged: onCartChanged,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove_circle_outline_rounded,
                                    color: AppStyles.dangerColor,
                                    size: 22,
                                  ),
                                  onPressed: () => _updateItemQuantity(
                                    item,
                                    item.quantity - 1,
                                    onCartChanged: onCartChanged,
                                  ),
                                ),
                                Text(
                                  item.quantity.toString(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.add_circle_outline_rounded,
                                    color: AppStyles.successColor,
                                    size: 22,
                                  ),
                                  onPressed: () => _updateItemQuantity(
                                    item,
                                    item.quantity + 1,
                                    onCartChanged: onCartChanged,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: AppStyles.spacingMd),
          const Divider(height: 1),
          const SizedBox(height: AppStyles.spacingMd),
          CustomTextField(
            controller: _discountController,
            labelText: 'Diskon (%)',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) {
              setState(() {});
              onCartChanged?.call();
            },
            suffixText: '%',
          ),
          const SizedBox(height: AppStyles.spacingMd),
          _buildPriceRow('Subtotal', _subtotal, AppStyles.gray700),
          const SizedBox(height: AppStyles.spacingXs),
          _buildPriceRow(
            'Diskon (${_effectiveDiscountPercentage.toStringAsFixed(_effectiveDiscountPercentage % 1 == 0 ? 0 : 1)}%)',
            _discountAmount,
            AppStyles.dangerColor,
          ),
          const SizedBox(height: AppStyles.spacingSm),
          _buildPriceRow(
            'Total Harga',
            _totalPrice,
            AppStyles.primaryColor,
            isBold: true,
          ),
          const SizedBox(height: AppStyles.spacingMd),
          CustomButton(
            text: 'Proses Pembayaran',
            onPressed: () => _processCheckout(isBottomSheet: isBottomSheet),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, Color color,
      {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$label:',
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: AppStyles.gray600,
          ),
        ),
        Text(
          '${AppConstants.defaultCurrency} ${CurrencyInputFormatter.formatFromNumber(amount)}',
          style: TextStyle(
            fontSize: isBold ? 18 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

// Helper class untuk menggabungkan TransactionItem dan Product di keranjang
class TransactionItemWithProduct extends Equatable {
  final Product product;
  final double soldPrice;
  final int quantity;

  const TransactionItemWithProduct({
    required this.product,
    required this.soldPrice,
    required this.quantity,
  });

  @override
  List<Object?> get props => [product.id, soldPrice, quantity];

  double get originalUnitPrice => product.sellingPrice;

  double get negotiatedDiscount =>
      (originalUnitPrice - soldPrice).clamp(0.0, originalUnitPrice);

  TransactionItemWithProduct copyWith({
    Product? product,
    double? soldPrice,
    int? quantity,
  }) {
    return TransactionItemWithProduct(
      product: product ?? this.product,
      soldPrice: soldPrice ?? this.soldPrice,
      quantity: quantity ?? this.quantity,
    );
  }
}
