import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:app/features/admin/orders/widgets/orderMapHelpers.dart';

class OrderDetailsLocationCard extends StatelessWidget {
  final LatLng adminPoint;
  final String adminAddress;
  final bool isLocatingAdmin;
  final VoidCallback onRefreshAdminLocation;
  final LatLng? devicePoint;
  final String? deviceAddress;
  final LatLng? destPoint;
  final String destAddress;
  final double discrepancyKm;
  final double deliveryDistanceKm;
  final bool isFraudFlagged;
  final VoidCallback onOpenNavigation;

  const OrderDetailsLocationCard({
    super.key,
    required this.adminPoint,
    required this.adminAddress,
    required this.isLocatingAdmin,
    required this.onRefreshAdminLocation,
    required this.devicePoint,
    required this.deviceAddress,
    required this.destPoint,
    required this.destAddress,
    required this.discrepancyKm,
    required this.deliveryDistanceKm,
    required this.isFraudFlagged,
    required this.onOpenNavigation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isFraudFlagged ? const Color(0xFFFFF1F2) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFraudFlagged ? const Color(0xFFFDA4AF) : const Color(0xFFE2E8F0),
          width: isFraudFlagged ? 1.5 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '3-LOCATION ROUTE & FRAUD CHECK',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF64748B),
                    letterSpacing: 0.5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isFraudFlagged ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isFraudFlagged ? 'HIGH RISK' : 'VERIFIED',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isFraudFlagged ? const Color(0xFFB91C1C) : const Color(0xFF15803D),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  isFraudFlagged ? Icons.warning_amber_rounded : Icons.shield_rounded,
                  size: 16,
                  color: isFraudFlagged ? const Color(0xFFE11D48) : const Color(0xFF16A34A),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isFraudFlagged
                        ? 'High Discrepancy (${discrepancyKm.toStringAsFixed(2)} km) • Device GPS far from delivery point'
                        : (discrepancyKm > 0
                            ? 'Device GPS verified • Placed ${discrepancyKm.toStringAsFixed(2)} km from destination'
                            : 'Device GPS and Delivery Address match'),
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isFraudFlagged ? const Color(0xFFE11D48) : const Color(0xFF16A34A),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 3-Stop Stepper
            _buildInDriveStop(
              'A',
              const Color(0xFF16A34A),
              'Admin Live Location (Origin)',
              adminAddress,
              '${adminPoint.latitude.toStringAsFixed(4)}, ${adminPoint.longitude.toStringAsFixed(4)}',
              isLive: true,
              isLoading: isLocatingAdmin,
              onRefresh: onRefreshAdminLocation,
            ),
            _buildInDriveStepDivider('${deliveryDistanceKm.toStringAsFixed(1)} km delivery leg'),
            _buildInDriveStop(
              'B',
              const Color(0xFF2563EB),
              'Orderer User GPS (Captured at Checkout)',
              deviceAddress ?? (devicePoint != null ? 'GPS Recorded' : 'GPS Not Captured'),
              devicePoint != null
                  ? '${devicePoint!.latitude.toStringAsFixed(4)}, ${devicePoint!.longitude.toStringAsFixed(4)}'
                  : 'No GPS data',
            ),
            _buildInDriveStepDivider('${discrepancyKm.toStringAsFixed(1)} km to drop-off'),
            _buildInDriveStop(
              'C',
              const Color(0xFFE11D48),
              'Deliver To (Destination Address)',
              destAddress,
              destPoint != null
                  ? '${destPoint!.latitude.toStringAsFixed(4)}, ${destPoint!.longitude.toStringAsFixed(4)}'
                  : 'Address only',
            ),
            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF185B3A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: onOpenNavigation,
                    icon: const Icon(Icons.navigation_rounded, size: 18),
                    label: Text(
                      'View Map & Navigation',
                      style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0F172A),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      if (destPoint != null) {
                        launchGoogleMapsNavigation(
                          origin: adminPoint,
                          destination: destPoint!,
                          waypoint: devicePoint,
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Destination coordinates unavailable')),
                        );
                      }
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 16, color: Color(0xFF16A34A)),
                    label: Text(
                      'Google Maps',
                      style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInDriveStop(
    String label,
    Color color,
    String title,
    String subtitle,
    String coords, {
    bool isLive = false,
    bool isLoading = false,
    VoidCallback? onRefresh,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF475569),
                    ),
                  ),
                  if (isLive) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFF86EFAC), width: 0.8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: Color(0xFF16A34A),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'LIVE GPS',
                            style: GoogleFonts.outfit(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF15803D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (onRefresh != null) ...[
                    const Spacer(),
                    InkWell(
                      onTap: isLoading ? null : onRefresh,
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: isLoading
                            ? const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(strokeWidth: 1.5, color: Color(0xFF16A34A)),
                              )
                            : const Icon(Icons.refresh_rounded, size: 14, color: Color(0xFF16A34A)),
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                subtitle,
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Text(
                coords,
                style: GoogleFonts.outfit(fontSize: 10, color: const Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInDriveStepDivider(String label) {
    return Container(
      margin: const EdgeInsets.only(left: 10, top: 2, bottom: 2),
      padding: const EdgeInsets.only(left: 16),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: Color(0xFFCBD5E1), width: 1.5)),
      ),
      child: Text(
        label,
        style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)),
      ),
    );
  }
}
