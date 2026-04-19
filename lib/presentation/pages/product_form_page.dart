import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/entities/product.dart';
import '../../core/util/currency_input_formatter.dart';
import '../../core/util/local_image_storage.dart';
import '../manager/product_provider.dart';
import '../utils/app_styles.dart';
import '../../core/util/date_converter.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/product_image_view.dart';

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
  String? _originalImagePath;
  bool _hasNewImageSelection = false;
  bool _imageRemoved = false;

  bool get _isEditMode => widget.product != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _costPriceController = TextEditingController(
      text: widget.product != null
          ? CurrencyInputFormatter.formatFromNumber(widget.product!.costPrice)
          : '',
    );
    _sellingPriceController = TextEditingController(
      text: widget.product != null
          ? CurrencyInputFormatter.formatFromNumber(widget.product!.sellingPrice)
          : '',
    );
    _stockController = TextEditingController(
      text: widget.product?.stock.toString() ?? '',
    );
    _buyDateController = TextEditingController(
      text: widget.product != null 
          ? DateConverter.formatForEdit(widget.product!.buyDate)
          : DateConverter.formatDate(DateTime.now()),
    );
    _expiredDateController = TextEditingController(
      text: widget.product != null 
          ? DateConverter.formatForEdit(widget.product!.expiredDate)
          : '',
    );
    _imagePath = widget.product?.imagePath;
    _originalImagePath = widget.product?.imagePath;
    _recoverLostImage();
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

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
        _hasNewImageSelection = true;
        _imageRemoved = false;
      });
    }
  }

  Future<void> _recoverLostImage() async {
    final picker = ImagePicker();
    final lostData = await picker.retrieveLostData();

    if (!mounted || lostData.isEmpty) return;

    final recoveredFile = (lostData.files != null && lostData.files!.isNotEmpty)
        ? lostData.files!.first
        : lostData.file;
    if (recoveredFile == null) return;

    setState(() {
      _imagePath = recoveredFile.path;
      _hasNewImageSelection = true;
      _imageRemoved = false;
    });
  }

  void _removeImage() {
    setState(() {
      _imagePath = null;
      _hasNewImageSelection = false;
      _imageRemoved = true;
    });
  }

  Future<void> _showImageSourcePicker() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppStyles.spacingLg,
            AppStyles.spacingLg,
            AppStyles.spacingLg,
            AppStyles.spacingXl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih Sumber Gambar',
                style: AppStyles.headline3.copyWith(fontSize: 18),
              ),
              AppStyles.verticalSpacingXs,
              Text(
                'Ambil foto langsung atau pilih dari galeri.',
                style: AppStyles.bodyText2.copyWith(color: AppStyles.gray500),
              ),
              AppStyles.verticalSpacingLg,
              Row(
                children: [
                  Expanded(
                    child: _buildImageSourceAction(
                      icon: Icons.camera_alt_rounded,
                      title: 'Kamera',
                      subtitle: 'Foto produk sekarang',
                      color: AppStyles.primaryColor,
                      onTap: () {
                        Navigator.of(context).pop();
                        _pickImage(ImageSource.camera);
                      },
                    ),
                  ),
                  AppStyles.horizontalSpacingMd,
                  Expanded(
                    child: _buildImageSourceAction(
                      icon: Icons.photo_library_rounded,
                      title: 'Galeri',
                      subtitle: 'Pilih foto tersimpan',
                      color: AppStyles.infoColor,
                      onTap: () {
                        Navigator.of(context).pop();
                        _pickImage(ImageSource.gallery);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateConverter.parseDateFlexible(controller.text),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        controller.text = DateConverter.formatDate(picked);
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      String? finalImagePath = _imagePath;

      if (_imageRemoved) {
        finalImagePath = null;
      } else if (_hasNewImageSelection &&
          _imagePath != null &&
          _imagePath!.isNotEmpty) {
        finalImagePath = await LocalImageStorage.saveProductImage(_imagePath!);
      }

      final product = Product(
        id: widget.product?.id,
        name: _nameController.text,
        costPrice: CurrencyInputFormatter.parseToDouble(
          _costPriceController.text,
        ),
        sellingPrice: CurrencyInputFormatter.parseToDouble(
          _sellingPriceController.text,
        ),
        stock: int.parse(_stockController.text),
        buyDate: _buyDateController.text,
        expiredDate: _expiredDateController.text.isNotEmpty
            ? _expiredDateController.text
            : null,
        imagePath: finalImagePath,
      );

      final notifier = ref.read(productNotifierProvider.notifier);
      final isEdit = widget.product != null;
      if (!isEdit) {
        await notifier.addProduct(product);
      } else {
        await notifier.editProduct(product);
        if (_originalImagePath != null &&
            _originalImagePath!.isNotEmpty &&
            _originalImagePath != finalImagePath) {
          await LocalImageStorage.deleteProductImage(_originalImagePath);
        }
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
          _isEditMode ? 'Edit Produk' : 'Tambah Produk',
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
              Container(
                padding: const EdgeInsets.all(AppStyles.spacingLg),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppStyles.primaryColor, Color(0xFF667EEA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.inventory_2_rounded,
                        color: Colors.white,
                      ),
                    ),
                    AppStyles.verticalSpacingMd,
                    Text(
                      _isEditMode ? 'Perbarui data produk' : 'Tambahkan produk baru',
                      style: AppStyles.headline3.copyWith(
                        color: Colors.white,
                        fontSize: 22,
                      ),
                    ),
                    AppStyles.verticalSpacingXs,
                    Text(
                      'Lengkapi foto, harga, stok, dan tanggal penting agar katalog tetap rapi.',
                      style: AppStyles.bodyText2.copyWith(
                        color: Colors.white.withOpacity(0.86),
                      ),
                    ),
                  ],
                ),
              ),
              AppStyles.verticalSpacingLg,
              _buildSectionCard(
                title: 'Foto Produk',
                subtitle: 'Gunakan kamera atau pilih dari galeri agar produk mudah dikenali.',
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _showImageSourcePicker,
                      child: Container(
                        height: 190,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppStyles.gray100,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppStyles.gray200,
                            width: 1.2,
                          ),
                        ),
                        child: _imagePath != null && _imagePath!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    ProductImageView(
                                      imagePath: _imagePath,
                                      fit: BoxFit.cover,
                                      errorFallback: Container(
                                        color: AppStyles.gray100,
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.broken_image_rounded,
                                          size: 52,
                                          color: AppStyles.gray500,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 12,
                                      right: 12,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.55),
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.edit_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              'Ubah foto',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Stack(
                                fit: StackFit.expand,
                                children: [
                                  const ProductImageView(
                                    fit: BoxFit.cover,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(18),
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withOpacity(0.45),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 68,
                                        height: 68,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: const Icon(
                                          Icons.add_a_photo_rounded,
                                          size: 30,
                                          color: AppStyles.primaryColor,
                                        ),
                                      ),
                                      AppStyles.verticalSpacingMd,
                                      Text(
                                        'Tambahkan foto produk',
                                        style: AppStyles.subtitle1.copyWith(
                                          color: Colors.white,
                                          fontSize: 17,
                                        ),
                                      ),
                                      AppStyles.verticalSpacingXs,
                                      Text(
                                        'Ketuk area ini untuk buka kamera atau galeri',
                                        style: AppStyles.bodyText2.copyWith(
                                          color: Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                      ),
                    ),
                    AppStyles.verticalSpacingMd,
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_rounded),
                            label: const Text('Buka Kamera'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppStyles.primaryColor,
                              side: const BorderSide(color: AppStyles.primaryColor),
                              padding: const EdgeInsets.symmetric(
                                vertical: AppStyles.spacingMd,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        AppStyles.horizontalSpacingMd,
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_rounded),
                            label: const Text('Pilih Galeri'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppStyles.gray700,
                              side: const BorderSide(color: AppStyles.gray300),
                              padding: const EdgeInsets.symmetric(
                                vertical: AppStyles.spacingMd,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_imagePath != null ||
                        (_isEditMode &&
                            _originalImagePath != null &&
                            !_imageRemoved))
                      Padding(
                        padding: const EdgeInsets.only(top: AppStyles.spacingMd),
                        child: SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            onPressed: _removeImage,
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppStyles.dangerColor,
                            ),
                            label: const Text(
                              'Hapus Foto',
                              style: TextStyle(color: AppStyles.dangerColor),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              AppStyles.verticalSpacingMd,
              _buildSectionCard(
                title: 'Informasi Produk',
                subtitle: 'Masukkan identitas dan nilai jual produk.',
                child: Column(
                  children: [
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
                    CustomTextField(
                      controller: _costPriceController,
                      labelText: 'Harga Beli',
                      keyboardType: TextInputType.number,
                      inputFormatters: [CurrencyInputFormatter()],
                      prefixText: 'Rp ',
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty ||
                            CurrencyInputFormatter.parseToDouble(value) <= 0) {
                          return 'Harga beli tidak valid';
                        }
                        return null;
                      },
                    ),
                    CustomTextField(
                      controller: _sellingPriceController,
                      labelText: 'Harga Jual',
                      keyboardType: TextInputType.number,
                      inputFormatters: [CurrencyInputFormatter()],
                      prefixText: 'Rp ',
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty ||
                            CurrencyInputFormatter.parseToDouble(value) <= 0) {
                          return 'Harga jual tidak valid';
                        }
                        return null;
                      },
                    ),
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
                  ],
                ),
              ),
              AppStyles.verticalSpacingMd,
              _buildSectionCard(
                title: 'Tanggal Produk',
                subtitle: 'Simpan informasi tanggal beli dan kadaluarsa.',
                child: Column(
                  children: [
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
                    CustomTextField(
                      controller: _expiredDateController,
                      labelText: 'Tanggal Kadaluarsa (Opsional)',
                      readOnly: true,
                      onTap: () => _selectDate(context, _expiredDateController),
                      suffixIcon: Icons.calendar_today,
                    ),
                  ],
                ),
              ),
              AppStyles.verticalSpacingLg,
              CustomButton(
                text: _isEditMode ? 'Simpan Perubahan' : 'Tambah Produk',
                onPressed: () => _submitForm(),
                icon: Icon(
                  _isEditMode ? Icons.save_rounded : Icons.add_box_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppStyles.spacingLg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.headline3.copyWith(fontSize: 18),
          ),
          AppStyles.verticalSpacingXs,
          Text(
            subtitle,
            style: AppStyles.bodyText2.copyWith(color: AppStyles.gray500),
          ),
          AppStyles.verticalSpacingMd,
          child,
        ],
      ),
    );
  }

  Widget _buildImageSourceAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(AppStyles.spacingMd),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            AppStyles.verticalSpacingMd,
            Text(
              title,
              style: AppStyles.subtitle1.copyWith(
                color: AppStyles.gray800,
                fontSize: 16,
              ),
            ),
            AppStyles.verticalSpacingXs,
            Text(
              subtitle,
              style: AppStyles.bodyText2.copyWith(color: AppStyles.gray500),
            ),
          ],
        ),
      ),
    );
  }
}
