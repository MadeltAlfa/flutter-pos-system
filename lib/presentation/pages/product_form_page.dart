import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../domain/entities/product.dart';
import '../manager/product_provider.dart';
import '../utils/app_styles.dart';
import '../../core/util/date_converter.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class ProductFormPage extends ConsumerStatefulWidget {
  final Product? product; // Untuk mode edit

  const ProductFormPage({super.key, this.product});

  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends ConsumerState<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _costPriceController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _stockController;
  late TextEditingController _buyDateController;
  late TextEditingController _expiredDateController;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _costPriceController = TextEditingController(
      text: widget.product?.costPrice.toStringAsFixed(0) ?? '',
    );
    _sellingPriceController = TextEditingController(
      text: widget.product?.sellingPrice.toStringAsFixed(0) ?? '',
    );
    _stockController = TextEditingController(
      text: widget.product?.stock.toString() ?? '',
    );
    _buyDateController = TextEditingController(
      text:
          widget.product?.buyDate ??
          DateConverter.formatDate(DateTime.now()),
    );
    _expiredDateController = TextEditingController(
      text: widget.product?.expiredDate ?? '',
    );
    _imagePath = widget.product?.imagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _stockController.dispose();
    _buyDateController.dispose();
    _expiredDateController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(controller.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        controller.text = DateConverter.formatDate(picked);
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final product = Product(
        id: widget.product?.id,
        name: _nameController.text,
        costPrice: double.parse(_costPriceController.text),
        sellingPrice: double.parse(_sellingPriceController.text),
        stock: int.parse(_stockController.text),
        buyDate: _buyDateController.text,
        expiredDate: _expiredDateController.text.isNotEmpty
            ? _expiredDateController.text
            : null,
        imagePath: _imagePath,
      );

      final notifier = ref.read(productNotifierProvider.notifier);
      final isEdit = widget.product != null;
      if (!isEdit) {
        notifier.addProduct(product);
      } else {
        notifier.editProduct(product);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 8),
              Text(isEdit ? 'Produk berhasil diperbarui!' : 'Produk berhasil ditambahkan!'),
            ],
          ),
          backgroundColor: AppStyles.successColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(AppStyles.spacingMd),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.gray50,
      appBar: AppBar(
        title: Text(
          widget.product == null ? 'Tambah Produk' : 'Edit Produk',
          style: AppStyles.headline1.copyWith(color: Colors.white, fontSize: 20),
        ),
        backgroundColor: AppStyles.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppStyles.spacingMd),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Picker
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppStyles.gray200,
                    borderRadius: BorderRadius.circular(AppStyles.spacingSm),
                    border: Border.all(color: AppStyles.gray400),
                  ),
                  child: _imagePath != null && _imagePath!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppStyles.spacingSm,
                          ),
                          child: Image.file(
                            File(_imagePath!),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                                  Icons.broken_image,
                                  size: 50,
                                  color: AppStyles.gray500,
                                ),
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.camera_alt,
                              size: 50,
                              color: AppStyles.gray500,
                            ),
                            AppStyles.verticalSpacingSm,
                            Text(
                              'Pilih Gambar Produk',
                              style: AppStyles.bodyText2.copyWith(
                                color: AppStyles.gray600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              AppStyles.verticalSpacingMd,

              CustomTextField(
                controller: _nameController,
                labelText: 'Nama Produk',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama produk tidak boleh kosong';
                  }
                  return null;
                },
              ),
              AppStyles.verticalSpacingMd,
              CustomTextField(
                controller: _costPriceController,
                labelText: 'Harga Beli',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null ||
                      value.isEmpty ||
                      double.tryParse(value) == null) {
                    return 'Harga beli tidak valid';
                  }
                  return null;
                },
              ),
              AppStyles.verticalSpacingMd,
              CustomTextField(
                controller: _sellingPriceController,
                labelText: 'Harga Jual',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null ||
                      value.isEmpty ||
                      double.tryParse(value) == null) {
                    return 'Harga jual tidak valid';
                  }
                  return null;
                },
              ),
              AppStyles.verticalSpacingMd,
              CustomTextField(
                controller: _stockController,
                labelText: 'Stok',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null ||
                      value.isEmpty ||
                      int.tryParse(value) == null) {
                    return 'Stok tidak valid';
                  }
                  return null;
                },
              ),
              AppStyles.verticalSpacingMd,
              CustomTextField(
                controller: _buyDateController,
                labelText: 'Tanggal Beli',
                readOnly: true,
                onTap: () => _selectDate(context, _buyDateController),
                suffixIcon: Icons.calendar_today,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tanggal beli tidak boleh kosong';
                  }
                  return null;
                },
              ),
              AppStyles.verticalSpacingMd,
              CustomTextField(
                controller: _expiredDateController,
                labelText: 'Tanggal Kadaluarsa (Opsional)',
                readOnly: true,
                onTap: () => _selectDate(context, _expiredDateController),
                suffixIcon: Icons.calendar_today,
              ),
              AppStyles.verticalSpacingLg,
              CustomButton(
                text: widget.product == null
                    ? 'Tambah Produk'
                    : 'Simpan Perubahan',
                onPressed: _submitForm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
