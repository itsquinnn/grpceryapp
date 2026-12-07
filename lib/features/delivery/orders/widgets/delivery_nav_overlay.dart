import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/models/routeStep.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/delivery/orders/widgets/deliveryRouteMetric.dart';

/// Top floating controls for live delivery navigation: Products selector pill + turn guidance card.
class DeliveryNavTopBanner extends StatelessWidget {
  final String? selectedProductName;
  final int itemCount;
  final RouteStep? currentStep;
  final String distanceKm;
  final int durationMins;
  final VoidCallback onProductsTap;
  final VoidCallback onOpenExternalMap;

  const DeliveryNavTopBanner({
    super.key,
    required this.selectedProductName,
    required this.itemCount,
    required this.currentStep,
    required this.distanceKm,
    required this.durationMins,
    required this.onProductsTap,
    required this.onOpenExternalMap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: GestureDetector(
            onTap: onProductsTap,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 220),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      selectedProductName ??
                          (itemCount > 0 ? 'Products ($itemCount)' : 'Products'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        color: AppColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 17,
                    color: Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.turn_right_rounded,
                  color: AppColors.success,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentStep != null
                          ? currentStep!.instruction
                          : 'Head toward destination',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentStep != null
                          ? 'In ${currentStep!.distanceMeters.toStringAsFixed(0)} meters'
                          : '$distanceKm km remaining • ~${durationMins > 0 ? durationMins : 1} mins',
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF64748B),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onOpenExternalMap,
                icon: const Icon(
                  Icons.open_in_new_rounded,
                  color: AppColors.textSecondary,
                ),
                tooltip: 'Open Google Maps',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bottom floating customer summary, route metrics, center-on-location FAB, and Mark Delivered CTA.
class DeliveryNavBottomCard extends StatelessWidget {
  final String customerName;
  final String destinationAddress;
  final String distanceKm;
  final int durationMins;
  final String paymentMethod;
  final bool isPaid;
  final VoidCallback onCenterMyLocation;
  final VoidCallback onCallCustomer;
  final VoidCallback onMarkDelivered;

  const DeliveryNavBottomCard({
    super.key,
    required this.customerName,
    required this.destinationAddress,
    required this.distanceKm,
    required this.durationMins,
    required this.paymentMethod,
    required this.isPaid,
    required this.onCenterMyLocation,
    required this.onCallCustomer,
    required this.onMarkDelivered,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 16, bottom: 12),
          child: Material(
            color: Colors.white,
            shape: const CircleBorder(),
            elevation: 4,
            shadowColor: Colors.black26,
            child: IconButton(
              icon: const Icon(
                Icons.my_location_rounded,
                color: AppColors.primary,
              ),
              tooltip: 'Center on my location',
              onPressed: onCenterMyLocation,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 16,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.border,
                    child: Text(
                      customerName.isNotEmpty
                          ? customerName[0].toUpperCase()
                          : 'C',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customerName,
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          destinationAddress,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 12.5,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onCallCustomer,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primaryMint,
                      foregroundColor: AppColors.success,
                    ),
                    icon: const Icon(Icons.phone_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: AppColors.divider),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  DeliveryRouteMetric(
                    icon: Icons.route_rounded,
                    value: '$distanceKm km',
                    label: 'Distance',
                  ),
                  DeliveryRouteMetric(
                    icon: Icons.timer_outlined,
                    value: '${durationMins > 0 ? durationMins : 1} min',
                    label: 'Est. Time',
                  ),
                  DeliveryRouteMetric(
                    icon: Icons.payments_outlined,
                    value: paymentMethod,
                    label: isPaid ? 'PAID' : 'COLLECT CASH',
                    highlight: !isPaid,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  onPressed: onMarkDelivered,
                  icon: const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: Text(
                    'Mark as Delivered',
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
