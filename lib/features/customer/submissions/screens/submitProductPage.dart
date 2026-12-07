import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/productQrSheet.dart';
import 'package:app/features/customer/submissions/providers/submissionProviders.dart';
import 'package:app/features/customer/submissions/providers/submissionRepository.dart';
import 'package:app/features/customer/submissions/widgets/submitProductFormSections.dart';
import 'package:app/features/customer/submissions/widgets/submitProductImagePickerCard.dart';

class SubmitProductPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialProduct;

  const SubmitProductPage({super.key, this.initialProduct});

  @override
  ConsumerState<SubmitProductPage> createState() => _SubmitProductPageState();
}

class _SubmitProductPageState extends ConsumerState<SubmitProductPage> {
  final _formKey = GlobalKey<FormState>();
  SubmissionRepository get _repo => ref.read(submissionRepositoryProvider);

  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _unitController = TextEditingController(text: '1 kg');
  final _stockController = TextEditingController(text: '50');
  final _descController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _pickupAddressController = TextEditingController();
  final _pickupPhoneController = TextEditingController();

  String get _selectedPickupTime =>
      ref.read(submitProductSelectedPickupTimeProvider);
  List<Map<String, dynamic>> get _categories =>
      ref.read(submitProductCategoriesProvider);
  String? get _selectedCategoryId =>
      ref.read(submitProductSelectedCategoryIdProvider);
  String? get _imageUrl => ref.read(submitProductImageUrlProvider);
  XFile? get _selectedImage => ref.read(submitProductSelectedImageProvider);
  bool get _isSaving => ref.read(submitProductIsSavingProvider);

  bool _isActive = true;
  bool _isPopular = false;
  bool _isTodaysChoice = false;
  bool _isSpecialDeal = false;

  static const List<String> _quickUnits = [
    '1 kg', '500 g', '250 g', '1 pc', '1 pack', '1 L', '500 ml',
  ];
  static const List<String> _pickupTimeSlots = [
    'Morning (9 AM - 12 PM)',
    'Afternoon (1 PM - 5 PM)',
    'Evening (5 PM - 8 PM)',
    'Tomorrow Morning (9 AM - 12 PM)',
    'Anytime Today',
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();

    final user = ref.read(authRepositoryProvider).currentUser;
    _pickupPhoneController.text = user?['phone']?.toString() ?? '';

    if (widget.initialProduct != null) {
      final p = widget.initialProduct!;
      _titleController.text = p['title']?.toString() ?? '';

      final pricePaise = p['price_paise'] is int
          ? p['price_paise'] as int
          : int.tryParse(p['price_paise']?.toString() ?? '0') ?? 0;
      _priceController.text =
          (pricePaise / 100).toStringAsFixed(pricePaise % 100 == 0 ? 0 : 2);

      if (p['original_price_paise'] != null) {
        final origPaise = p['original_price_paise'] is int
            ? p['original_price_paise'] as int
            : int.tryParse(p['original_price_paise']?.toString() ?? '0') ?? 0;
        if (origPaise > 0) {
          _originalPriceController.text =
              (origPaise / 100).toStringAsFixed(origPaise % 100 == 0 ? 0 : 2);
        }
      }

      _unitController.text = p['unit']?.toString() ?? '1 kg';
      _stockController.text = (p['stock_quantity'] ?? 50).toString();
      _descController.text = p['description']?.toString() ?? '';
      _caloriesController.text = p['calories']?.toString() ?? '';
      _pickupAddressController.text = p['pickup_address']?.toString() ?? '';
      _pickupPhoneController.text =
          p['pickup_phone']?.toString() ?? _pickupPhoneController.text;

      _isActive = p['is_active'] ?? true;
      _isPopular = p['is_popular'] ?? false;
      _isTodaysChoice = p['is_todays_choice'] ?? false;
      _isSpecialDeal = p['is_special_deal'] ?? false;

      Future.microtask(() {
        if (!mounted) return;
        ref.read(submitProductImageUrlProvider.notifier).state =
            p['image_url']?.toString();
        if (p['pickup_time'] != null) {
          ref.read(submitProductSelectedPickupTimeProvider.notifier).state =
              p['pickup_time'].toString();
        }
        ref.read(submitProductSelectedCategoryIdProvider.notifier).state =
            p['category_id']?.toString();
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _originalPriceController.dispose();
    _unitController.dispose();
    _stockController.dispose();
    _descController.dispose();
    _caloriesController.dispose();
    _pickupAddressController.dispose();
    _pickupPhoneController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final cats = await _repo.fetchCategories();
    if (mounted) {
      ref.read(submitProductCategoriesProvider.notifier).state = cats;
      if (_selectedCategoryId == null && cats.isNotEmpty) {
        ref.read(submitProductSelectedCategoryIdProvider.notifier).state =
            cats.first['id']?.toString();
      }
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final authRepo = ref.read(authRepositoryProvider);
    final title = _titleController.text.trim();
    final priceStr = _priceController.text.trim();
    final origPriceStr = _originalPriceController.text.trim();
    final unit = _unitController.text.trim();
    final stockStr = _stockController.text.trim();
    final desc = _descController.text.trim();
    final calories = _caloriesController.text.trim();
    final pickupAddress = _pickupAddressController.text.trim();
    final pickupPhone = _pickupPhoneController.text.trim();

    final price = double.tryParse(priceStr) ?? 0.0;
    final pricePaise = (price * 100).round();

    int? origPricePaise;
    if (origPriceStr.isNotEmpty) {
      final origPrice = double.tryParse(origPriceStr) ?? 0.0;
      if (origPrice > 0) {
        if (origPrice < price) {
          _showToast(
            'Original Price (MRP) cannot be less than Selling Price',
            isError: true,
          );
          return;
        }
        origPricePaise = (origPrice * 100).round();
      }
    }

    final stock = int.tryParse(stockStr) ?? 50;
    ref.read(submitProductIsSavingProvider.notifier).state = true;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      String? finalImageUrl = _imageUrl;

      if (_selectedImage != null) {
        final bytes = await _selectedImage!.readAsBytes();
        final uploaded = await _repo.uploadProductImage(
          authRepo.authHeaders,
          bytes,
          _selectedImage!.name,
        );
        if (uploaded != null) finalImageUrl = uploaded;
      }

      final Map<String, dynamic> payload = {
        'title': title,
        'price_paise': pricePaise,
        'unit': unit.isNotEmpty ? unit : '1 kg',
        'stock_quantity': stock,
        'pickup_address': pickupAddress,
        'pickup_phone': pickupPhone,
        'pickup_time': _selectedPickupTime,
        'is_popular': _isPopular,
        'is_todays_choice': _isTodaysChoice,
        'is_special_deal': _isSpecialDeal,
      };

      if (finalImageUrl != null && finalImageUrl.isNotEmpty) {
        payload['image_url'] = finalImageUrl;
      }
      if (_selectedCategoryId != null) {
        payload['category_id'] = _selectedCategoryId;
      }
      if (origPricePaise != null) {
        payload['original_price_paise'] = origPricePaise;
      }
      if (desc.isNotEmpty) payload['description'] = desc;
      if (calories.isNotEmpty) payload['calories'] = calories;

      if (widget.initialProduct != null) {
        final id = widget.initialProduct!['id']?.toString() ?? '';
        payload['is_active'] = _isActive;
        final success =
            await _repo.updateProduct(authRepo.authHeaders, id, payload);

        if (success && mounted) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                'Product updated successfully!',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              margin: const EdgeInsets.all(16),
            ),
          );
          navigator.pop(true);
        } else {
          throw Exception('Failed to update product');
        }
      } else {
        final result =
            await _repo.submitProductForApproval(authRepo.authHeaders, payload);

        if (result != null && mounted) {
          final createdProduct = result['product'] ?? payload;

          messenger.showSnackBar(
            SnackBar(
              content: Text(
                'Product submitted! Admin will schedule pickup.',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              margin: const EdgeInsets.all(16),
            ),
          );

          navigator.pop(true);

          Future.microtask(() {
            final rootCtx = navigator.context;
            if (rootCtx.mounted) {
              showModalBottomSheet(
                context: rootCtx,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => ProductQrSheet(product: createdProduct),
              );
            }
          });
        } else {
          throw Exception('Failed to submit product');
        }
      }
    } catch (e) {
      debugPrint('[SubmitProductPage] save error: $e');
      if (mounted) {
        _showToast(e.toString().replaceAll('Exception:', '').trim(), isError: true);
      }
    } finally {
      if (mounted) ref.read(submitProductIsSavingProvider.notifier).state = false;
    }
  }

  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13.5),
        ),
        backgroundColor: isError ? const Color(0xFFE11D48) : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(submitProductSelectedPickupTimeProvider);
    ref.watch(submitProductCategoriesProvider);
    ref.watch(submitProductSelectedCategoryIdProvider);
    ref.watch(submitProductImageUrlProvider);
    ref.watch(submitProductSelectedImageProvider);
    ref.watch(submitProductIsSavingProvider);
    ref.watch(submitProductUnitTickProvider);

    final isEditing = widget.initialProduct != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAF9),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? 'Edit Product' : 'Upload Product',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProduct,
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : Text(
                    isEditing ? 'Save' : 'Submit',
                    style: GoogleFonts.outfit(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            const SubmitProductImagePickerCard(),
            const SizedBox(height: 18),
            const SubmitProductSectionTitle(title: 'CLASSIFICATION & DETAILS'),
            const SizedBox(height: 6),
            SubmitProductDetailsSection(
              titleController: _titleController,
              categories: _categories,
              selectedCategoryId: _selectedCategoryId,
              onCategoryChanged: (val) => ref
                  .read(submitProductSelectedCategoryIdProvider.notifier)
                  .state = val,
            ),
            const SizedBox(height: 18),
            const SubmitProductSectionTitle(title: 'PRICING & INVENTORY'),
            const SizedBox(height: 6),
            SubmitProductPricingSection(
              priceController: _priceController,
              originalPriceController: _originalPriceController,
              unitController: _unitController,
              stockController: _stockController,
              quickUnits: _quickUnits,
              onUnitChipSelected: (u) {
                _unitController.text = u;
                ref.read(submitProductUnitTickProvider.notifier).state++;
              },
            ),
            const SizedBox(height: 18),
            const SubmitProductSectionTitle(
              title: 'PICKUP & LOGISTICS INFORMATION',
            ),
            const SizedBox(height: 6),
            SubmitProductPickupSection(
              pickupAddressController: _pickupAddressController,
              pickupPhoneController: _pickupPhoneController,
              selectedPickupTime: _selectedPickupTime,
              pickupTimeSlots: _pickupTimeSlots,
              onPickupTimeChanged: (val) => ref
                  .read(submitProductSelectedPickupTimeProvider.notifier)
                  .state = val,
            ),
            const SizedBox(height: 18),
            const SubmitProductSectionTitle(
              title: 'DESCRIPTION & NUTRITION (OPTIONAL)',
            ),
            const SizedBox(height: 6),
            SubmitProductDescriptionSection(
              descController: _descController,
              caloriesController: _caloriesController,
            ),
            const SizedBox(height: 26),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.qr_code_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            isEditing
                                ? 'Save Product Changes'
                                : 'Submit & Generate QR Pass',
                            style: GoogleFonts.outfit(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
