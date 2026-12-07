import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/customer/submissions/widgets/submitProductTextField.dart';

class SubmitProductSectionTitle extends StatelessWidget {
  final String title;
  const SubmitProductSectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 11.5,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF64748B),
        letterSpacing: 0.5,
      ),
    );
  }
}

class SubmitProductFormCard extends StatelessWidget {
  final List<Widget> children;
  const SubmitProductFormCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class SubmitProductDetailsSection extends StatelessWidget {
  final TextEditingController titleController;
  final List<Map<String, dynamic>> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onCategoryChanged;

  const SubmitProductDetailsSection({
    super.key,
    required this.titleController,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    final validCategoryIds = categories
        .map((c) => c['id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();
    final safeCategoryId =
        validCategoryIds.contains(selectedCategoryId) ? selectedCategoryId : null;

    return SubmitProductFormCard(
      children: [
        SubmitProductTextField(
          controller: titleController,
          label: 'Product Name',
          hint: 'e.g. Farm Fresh Alphonso Mangoes',
          icon: Icons.shopping_basket_outlined,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Please enter product name' : null,
        ),
        const Divider(height: 20, color: AppColors.divider),
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5EE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.category_outlined,
                size: 18,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Main Store Category',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: safeCategoryId,
                      isExpanded: true,
                      hint: Text(
                        'Select Category',
                        style: GoogleFonts.outfit(
                          color: AppColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF64748B),
                      ),
                      items: [
                        DropdownMenuItem<String>(
                          value: null,
                          child: Text(
                            'None (Uncategorized)',
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ),
                        ...categories.map((c) {
                          final id = c['id']?.toString() ?? '';
                          final label = (c['label'] ?? c['name'] ?? 'Category').toString();
                          return DropdownMenuItem<String>(
                            value: id,
                            child: Text(
                              label,
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          );
                        }),
                      ],
                      onChanged: onCategoryChanged,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SubmitProductPricingSection extends StatelessWidget {
  final TextEditingController priceController;
  final TextEditingController originalPriceController;
  final TextEditingController unitController;
  final TextEditingController stockController;
  final List<String> quickUnits;
  final ValueChanged<String> onUnitChipSelected;

  const SubmitProductPricingSection({
    super.key,
    required this.priceController,
    required this.originalPriceController,
    required this.unitController,
    required this.stockController,
    required this.quickUnits,
    required this.onUnitChipSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SubmitProductFormCard(
      children: [
        Row(
          children: [
            Expanded(
              child: SubmitProductTextField(
                controller: priceController,
                label: 'Selling Price (₹)',
                hint: '99',
                icon: Icons.currency_rupee_rounded,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SubmitProductTextField(
                controller: originalPriceController,
                label: 'MRP / Original (₹)',
                hint: '120 (Optional)',
                icon: Icons.discount_outlined,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 20, color: AppColors.divider),
        Row(
          children: [
            Expanded(
              child: SubmitProductTextField(
                controller: unitController,
                label: 'Unit / Weight',
                hint: '1 kg, 500 g',
                icon: Icons.scale_outlined,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SubmitProductTextField(
                controller: stockController,
                label: 'Stock Quantity',
                hint: '50',
                icon: Icons.inventory_2_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: quickUnits.map((u) {
            final isSelected = unitController.text == u;
            return InkWell(
              onTap: () => onUnitChipSelected(u),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFE8F5EE)
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  u,
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class SubmitProductPickupSection extends StatelessWidget {
  final TextEditingController pickupAddressController;
  final TextEditingController pickupPhoneController;
  final String selectedPickupTime;
  final List<String> pickupTimeSlots;
  final ValueChanged<String> onPickupTimeChanged;

  const SubmitProductPickupSection({
    super.key,
    required this.pickupAddressController,
    required this.pickupPhoneController,
    required this.selectedPickupTime,
    required this.pickupTimeSlots,
    required this.onPickupTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SubmitProductFormCard(
      children: [
        SubmitProductTextField(
          controller: pickupAddressController,
          label: 'Pickup Address / Location',
          hint: 'House/Shop No, Street, Landmark, City',
          icon: Icons.location_on_outlined,
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Pickup address is required for item collection'
              : null,
        ),
        const Divider(height: 20, color: AppColors.divider),
        SubmitProductTextField(
          controller: pickupPhoneController,
          label: 'Pickup Contact Phone',
          hint: '+977 9800000000',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Contact phone is required'
              : null,
        ),
        const Divider(height: 20, color: AppColors.divider),
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5EE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.access_time_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preferred Pickup Slot',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedPickupTime,
                      isExpanded: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF64748B),
                      ),
                      items: pickupTimeSlots.map((slot) {
                        return DropdownMenuItem<String>(
                          value: slot,
                          child: Text(
                            slot,
                            style: GoogleFonts.outfit(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) onPickupTimeChanged(val);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SubmitProductDescriptionSection extends StatelessWidget {
  final TextEditingController descController;
  final TextEditingController caloriesController;

  const SubmitProductDescriptionSection({
    super.key,
    required this.descController,
    required this.caloriesController,
  });

  @override
  Widget build(BuildContext context) {
    return SubmitProductFormCard(
      children: [
        SubmitProductTextField(
          controller: descController,
          label: 'Short Description',
          hint: 'Freshly harvested organic items directly from local growers...',
          icon: Icons.notes_rounded,
          maxLines: 3,
        ),
        const Divider(height: 20, color: AppColors.divider),
        SubmitProductTextField(
          controller: caloriesController,
          label: 'Calories / Details',
          hint: 'e.g. 52 kcal / 100g',
          icon: Icons.local_fire_department_outlined,
        ),
      ],
    );
  }
}
