import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Color orderDetailsStatusBg(String status) {
  switch (status.toLowerCase()) {
    case 'delivered':
      return const Color(0xFFDCFCE7);
    case 'on the way':
    case 'out for delivery':
      return const Color(0xFFF3E8FF);
    case 'packed':
    case 'processing':
      return const Color(0xFFDBEAFE);
    case 'cancelled':
      return const Color(0xFFFEE2E2);
    default:
      return const Color(0xFFFEF3C7);
  }
}

Color orderDetailsStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'delivered':
      return const Color(0xFF15803D);
    case 'on the way':
    case 'out for delivery':
      return const Color(0xFF7E22CE);
    case 'packed':
    case 'processing':
      return const Color(0xFF1D4ED8);
    case 'cancelled':
      return const Color(0xFFB91C1C);
    default:
      return const Color(0xFFB45309);
  }
}

class OrderDetailsStatusCard extends StatelessWidget {
  final String currentStatus;
  final Map<String, dynamic>? assignedPartner;
  final VoidCallback onAssignPartner;
  final ValueChanged<String> onUpdateStatus;

  const OrderDetailsStatusCard({
    super.key,
    required this.currentStatus,
    this.assignedPartner,
    required this.onAssignPartner,
    required this.onUpdateStatus,
  });

  int _getStatusStepIndex(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 0;
      case 'packed':
        return 1;
      case 'on the way':
      case 'out for delivery':
        return 2;
      case 'delivered':
        return 3;
      default:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lowerStatus = currentStatus.toLowerCase();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ORDER STATUS PROGRESSION',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                currentStatus,
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: orderDetailsStatusColor(currentStatus),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStepNode('Pending', 0),
              _buildStepLine(0),
              _buildStepNode('Packed', 1),
              _buildStepLine(1),
              _buildStepNode('On the way', 2),
              _buildStepLine(2),
              _buildStepNode('Delivered', 3),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildActionBtn(
                assignedPartner != null ? 'Reassign Partner' : 'Assign Delivery Partner',
                const Color(0xFFD97706),
                Icons.delivery_dining_rounded,
                onAssignPartner,
              ),
              if (lowerStatus == 'pending')
                _buildActionBtn(
                  'Mark as Packed',
                  const Color(0xFF2563EB),
                  Icons.inventory_2_outlined,
                  () => onUpdateStatus('Packed'),
                ),
              if (lowerStatus == 'packed')
                _buildActionBtn(
                  'Dispatch (On the way)',
                  const Color(0xFF7C3AED),
                  Icons.local_shipping_outlined,
                  () => onUpdateStatus('On the way'),
                ),
              if (lowerStatus == 'on the way')
                _buildActionBtn(
                  'Mark Delivered',
                  const Color(0xFF16A34A),
                  Icons.check_circle_outline_rounded,
                  () => onUpdateStatus('Delivered'),
                ),
              if (lowerStatus != 'delivered' && lowerStatus != 'cancelled')
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE11D48),
                    side: const BorderSide(color: Color(0xFFFDA4AF)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => onUpdateStatus('Cancelled'),
                  icon: const Icon(Icons.cancel_outlined, size: 15),
                  label: Text(
                    'Cancel Order',
                    style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          if (assignedPartner != null) ...[
            const SizedBox(height: 14),
            _buildAssignedPartnerTile(assignedPartner!),
          ],
        ],
      ),
    );
  }

  Widget _buildStepNode(String label, int index) {
    final currentIdx = _getStatusStepIndex(currentStatus);
    final isDone = currentIdx >= index;
    final isCurrent = currentIdx == index;

    return Column(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: isDone ? const Color(0xFF185B3A) : const Color(0xFFE2E8F0),
            shape: BoxShape.circle,
            border: isCurrent ? Border.all(color: const Color(0xFF4ADE80), width: 2) : null,
          ),
          child: Icon(
            isDone ? Icons.check : Icons.circle,
            size: 12,
            color: isDone ? Colors.white : const Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 9.5,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
            color: isDone ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int index) {
    final currentIdx = _getStatusStepIndex(currentStatus);
    final isDone = currentIdx > index;
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16),
        color: isDone ? const Color(0xFF185B3A) : const Color(0xFFE2E8F0),
      ),
    );
  }

  Widget _buildActionBtn(String label, Color color, IconData icon, VoidCallback onTap) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 15),
      label: Text(label, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildAssignedPartnerTile(Map<String, dynamic> partner) {
    final name = partner['full_name'] ?? 'Delivery Partner';
    final phone = partner['phone'] ?? '';
    final vehicle = '${partner['vehicle_type'] ?? 'Bike'} • ${partner['vehicle_number'] ?? 'N/A'}';
    final status = (partner['status'] ?? 'online').toString();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFF185B3A),
            child: Icon(Icons.delivery_dining_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Assigned Partner: ',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF166534),
                      ),
                    ),
                    Text(
                      name,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                Text(
                  '$vehicle  •  $phone',
                  style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: status == 'delivering' ? const Color(0xFFEFF6FF) : const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              status.toUpperCase(),
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: status == 'delivering' ? const Color(0xFF2563EB) : const Color(0xFF166534),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
