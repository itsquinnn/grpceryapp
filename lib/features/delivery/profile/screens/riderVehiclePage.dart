import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/toast.dart';

class RiderVehiclePage extends ConsumerStatefulWidget {
  final String initialVehicleType;

  const RiderVehiclePage({
    super.key,
    this.initialVehicleType = 'Bike',
  });

  @override
  ConsumerState<RiderVehiclePage> createState() => _RiderVehiclePageState();
}

class _RiderVehiclePageState extends ConsumerState<RiderVehiclePage> {
  final _formKey = GlobalKey<FormState>();
  late String _vehicleType;
  late final TextEditingController _plateCtrl;
  late final TextEditingController _modelCtrl;

  static const _vehicleOptions = [
    {'label': 'Bike', 'icon': Icons.two_wheeler_rounded},
    {'label': 'Scooter', 'icon': Icons.electric_scooter_rounded},
    {'label': 'Car', 'icon': Icons.directions_car_rounded},
    {'label': 'Cycle', 'icon': Icons.pedal_bike_rounded},
  ];

  @override
  void initState() {
    super.initState();
    final init = widget.initialVehicleType.trim();
    _vehicleType = _vehicleOptions.any(
      (o) => (o['label'] as String).toLowerCase() == init.toLowerCase(),
    )
        ? _vehicleOptions.firstWhere(
            (o) => (o['label'] as String).toLowerCase() == init.toLowerCase(),
          )['label'] as String
        : 'Bike';
    _plateCtrl = TextEditingController(text: 'Ba 92 Pa 4418');
    _modelCtrl = TextEditingController(text: 'Honda Shine • Black');
  }

  @override
  void dispose() {
    _plateCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    AppToast.success(
      context,
      '$_vehicleType (${_plateCtrl.text.trim()}) saved',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Vehicle Details',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Vehicle Type',
                style: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: _vehicleOptions.map((opt) {
                  final label = opt['label'] as String;
                  final icon = opt['icon'] as IconData;
                  final active = _vehicleType == label;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _vehicleType = label),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        margin: EdgeInsets.only(
                          right: label == _vehicleOptions.last['label'] ? 0 : 8,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              icon,
                              size: 24,
                              color: active
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              label,
                              style: GoogleFonts.outfit(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: active
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_vehicleType Number Plate',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _plateCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: _inputDecoration('e.g. Ba 92 Pa 4418'),
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      validator: (v) {
                        if (_vehicleType == 'Cycle') return null;
                        return (v == null || v.trim().isEmpty)
                            ? 'Enter vehicle number plate'
                            : null;
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '$_vehicleType Model & Color',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _modelCtrl,
                      decoration: _inputDecoration('e.g. Honda Shine • Black'),
                      style: GoogleFonts.outfit(fontSize: 13.5),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Save Vehicle Details',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }
}
