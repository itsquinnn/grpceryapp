import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Opens a bottom sheet asking who accepted the delivery:
/// - Top toggle: "Accepted by User" vs "Other / Relation"
/// - When "Other / Relation" is selected, asks for:
///   1) Name of the person who accepted it
///   2) Relation & contact details
/// Returns a formatted handover note string, or `null` if cancelled.
Future<String?> showDeliveryHandoverSheet(
  BuildContext context, {
  required String orderId,
  required String customerName,
}) {
  final shortId = orderId.length >= 8 ? orderId.substring(0, 8) : orderId;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _DeliveryHandoverSheetContent(
      shortId: shortId,
      customerName: customerName,
    ),
  );
}

class _DeliveryHandoverSheetContent extends StatefulWidget {
  final String shortId;
  final String customerName;

  const _DeliveryHandoverSheetContent({
    required this.shortId,
    required this.customerName,
  });

  @override
  State<_DeliveryHandoverSheetContent> createState() =>
      _DeliveryHandoverSheetContentState();
}

class _DeliveryHandoverSheetContentState
    extends State<_DeliveryHandoverSheetContent> {
  bool _acceptedByUser = true;
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _relationCtrl = TextEditingController(text: 'Family');
  final _phoneCtrl = TextEditingController();

  static const _quickRelations = [
    'Family',
    'Friend',
    'Neighbor',
    'Guard',
    'Other',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _relationCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_acceptedByUser) {
      Navigator.pop(context, 'Accepted by ${widget.customerName}');
      return;
    }
    if (_formKey.currentState?.validate() ?? false) {
      final receiver = _nameCtrl.text.trim();
      final relation = _relationCtrl.text.trim();
      final phone = _phoneCtrl.text.trim();
      Navigator.pop(context, 'Accepted by $receiver ($relation • $phone)');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF16A34A),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Confirm Delivery Handover',
                          style: GoogleFonts.quicksand(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'Order #${widget.shortId}',
                          style: GoogleFonts.outfit(
                            fontSize: 12.5,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Top Toggle: Accepted by User vs User Relation
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _buildToggleButton(
                      label: 'Accepted by User',
                      isSelected: _acceptedByUser,
                      onTap: () => setState(() => _acceptedByUser = true),
                    ),
                    const SizedBox(width: 4),
                    _buildToggleButton(
                      label: 'User Relation / Other',
                      isSelected: !_acceptedByUser,
                      onTap: () => setState(() => _acceptedByUser = false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (_acceptedByUser)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        color: Color(0xFF16A34A),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Order handed over directly to ${widget.customerName}.',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF166534),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                // Question 1: Name of person who accepted it
                Text(
                  '1. Who accepted the order?',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration('Receiver full name'),
                  style: GoogleFonts.outfit(fontSize: 13.5),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter receiver name' : null,
                ),
                const SizedBox(height: 14),

                // Question 2: Relation & Contact Details
                Text(
                  '2. Relation & contact details',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _quickRelations.map((rel) {
                    final active = _relationCtrl.text.trim() == rel;
                    return GestureDetector(
                      onTap: () => setState(() => _relationCtrl.text = rel),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF185B3A)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: active
                                ? const Color(0xFF185B3A)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Text(
                          rel,
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? Colors.white
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _relationCtrl,
                  decoration: _inputDecoration('Relation (e.g. Brother, Neighbor)'),
                  style: GoogleFonts.outfit(fontSize: 13.5),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter relation' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration('Receiver contact number'),
                  style: GoogleFonts.outfit(fontSize: 13.5),
                  validator: (v) => (v == null || v.trim().length < 7)
                      ? 'Enter valid contact number'
                      : null,
                ),
              ],

              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF185B3A),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Mark Delivered',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF185B3A) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.outfit(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF185B3A)),
      ),
    );
  }
}
