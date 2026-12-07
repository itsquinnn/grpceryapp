import 'package:flutter/material.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';

void showEditAddressSheet(
  BuildContext context, {
  required Map<String, dynamic> address,
  required String fallbackName,
  required String fallbackPhone,
  required Future<bool> Function(Map<String, dynamic> updates) onSave,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _EditAddressSheetContent(
      address: address,
      fallbackName: fallbackName,
      fallbackPhone: fallbackPhone,
      onSave: onSave,
    ),
  );
}

class _EditAddressSheetContent extends StatefulWidget {
  final Map<String, dynamic> address;
  final String fallbackName;
  final String fallbackPhone;
  final Future<bool> Function(Map<String, dynamic> updates) onSave;

  const _EditAddressSheetContent({
    required this.address,
    required this.fallbackName,
    required this.fallbackPhone,
    required this.onSave,
  });

  @override
  State<_EditAddressSheetContent> createState() => _EditAddressSheetContentState();
}

class _EditAddressSheetContentState extends State<_EditAddressSheetContent> {
  late final TextEditingController _labelController;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.address['label']?.toString() ?? '');
    _nameController = TextEditingController(
      text: widget.address['name']?.toString() ?? widget.fallbackName,
    );
    _phoneController = TextEditingController(
      text: widget.address['phone']?.toString() ?? widget.fallbackPhone,
    );
    _addressController = TextEditingController(text: widget.address['street']?.toString() ?? '');
  }

  @override
  void dispose() {
    _labelController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String labelText) {
    return InputDecoration(
      labelText: labelText,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1B6B44), width: 1.5),
      ),
    );
  }

  Future<void> _submit() async {
    if (_labelController.text.trim().isEmpty ||
        _nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final success = await widget.onSave({
        'label': _labelController.text.trim(),
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'street': _addressController.text.trim(),
      });
      if (success) {
        navigator.pop();
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Failed to update address.')),
        );
      }
    } catch (e) {
      debugPrint('Error updating address: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: EdgeInsets.only(
        top: 16,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppBottomSheetHandle(margin: EdgeInsets.only(bottom: 12)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edit Address',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2D2D2D),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _labelController,
            decoration: _fieldDecoration('Label (e.g. Home, Office, Work)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            decoration: _fieldDecoration('Recipient Full Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: _fieldDecoration('Recipient Phone Number'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _addressController,
            maxLines: 2,
            decoration: _fieldDecoration('Full Delivery Address'),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B6B44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Save Changes',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
