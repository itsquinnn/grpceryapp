import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'dart:convert';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/admin/promotions/providers/adminPromotionProviders.dart';

class PromotionsPage extends ConsumerStatefulWidget {
  const PromotionsPage({super.key});

  @override
  ConsumerState<PromotionsPage> createState() => _PromotionsPageState();
}

class _PromotionsPageState extends ConsumerState<PromotionsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedType = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchPromotions();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchPromotions() async {
    if (ref.read(adminPromotionsListProvider).isEmpty && mounted) {
      ref.read(adminPromotionsLoadingProvider.notifier).state = true;
    }
    try {
      final res = await http.get(
        Uri.parse('${AppConfig.apiUrl}/admin/promotions'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        final list = (data is List) ? data : (data['promotions'] ?? []);
        if (list.isNotEmpty) {
          ref.read(adminPromotionsListProvider.notifier).state = list;
          ref.read(adminPromotionsLoadingProvider.notifier).state = false;
          return;
        }
      }
    } catch (e) {
      debugPrint('Error fetching promotions: $e');
    }

    if (mounted) {
      if (ref.read(adminPromotionsListProvider).isEmpty) {
        ref.read(adminPromotionsListProvider.notifier).state =
            List<Map<String, dynamic>>.from(AdminMockData.promotions);
      }
      ref.read(adminPromotionsLoadingProvider.notifier).state = false;
    }
  }

  Future<void> _deletePromotion(dynamic id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Promotion?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to remove this coupon code?', style: GoogleFonts.outfit()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.outfit(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE11D48)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await http.delete(
        Uri.parse('${AppConfig.apiUrl}/admin/promotions?id=$id'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      _fetchPromotions();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Promotion deleted successfully')),
        );
      }
    } catch (e) {
      debugPrint('Error deleting promo: $e');
    }
  }

  void _showPromotionDialog({Map<String, dynamic>? promo}) {
    final isEdit = promo != null;
    final codeCtrl = TextEditingController(text: isEdit ? (promo['code'] ?? '') : '');
    final titleCtrl = TextEditingController(text: isEdit ? (promo['title'] ?? '') : '');
    final descCtrl = TextEditingController(text: isEdit ? (promo['description'] ?? '') : '');
    final discountCtrl = TextEditingController(text: isEdit ? (promo['discount_value']?.toString() ?? promo['discount_percent']?.toString() ?? '20') : '20');
    final minSpendCtrl = TextEditingController(text: isEdit ? (promo['min_order_amount']?.toString() ?? '300') : '300');
    String discountType = isEdit ? (promo['discount_type'] ?? 'percentage') : 'percentage';

    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEdit ? 'Edit Coupon Code' : 'Create New Coupon',
                          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildField('Coupon Code *', codeCtrl, 'e.g. MEGA50 or WELCOME20', isUpper: true),
                          const SizedBox(height: 14),
                          _buildField('Campaign Title *', titleCtrl, 'e.g. 20% Off Weekend Grocery Sale'),
                          const SizedBox(height: 14),
                          _buildField('Description', descCtrl, 'e.g. Valid on all fresh organic produce', maxLines: 2),
                          const SizedBox(height: 14),

                          // Discount Type Selector
                          Text('Discount Type', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF334155))),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: ChoiceChip(
                                  label: Text('Percentage (%)', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                                  selected: discountType == 'percentage',
                                  selectedColor: const Color(0xFFDCFCE7),
                                  onSelected: (val) => setDialogState(() => discountType = 'percentage'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ChoiceChip(
                                  label: Text('Fixed Amount (₹)', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                                  selected: discountType == 'fixed',
                                  selectedColor: const Color(0xFFDCFCE7),
                                  onSelected: (val) => setDialogState(() => discountType = 'fixed'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(child: _buildField('Discount Value *', discountCtrl, '20', isNumber: true)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildField('Min Order (₹)', minSpendCtrl, '300', isNumber: true)),
                            ],
                          ),
                          const SizedBox(height: 24),

                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF185B3A),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: isSaving ? null : () async {
                                if (codeCtrl.text.trim().isEmpty || titleCtrl.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Coupon Code and Title are required')),
                                  );
                                  return;
                                }

                                setDialogState(() => isSaving = true);
                                try {
                                  final payload = {
                                    if (isEdit) 'id': promo['id'],
                                    'code': codeCtrl.text.trim().toUpperCase(),
                                    'title': titleCtrl.text.trim(),
                                    'description': descCtrl.text.trim(),
                                    'discount_type': discountType,
                                    'discount_value': double.tryParse(discountCtrl.text) ?? 20.0,
                                    'min_order_amount': double.tryParse(minSpendCtrl.text) ?? 0.0,
                                    'is_active': true,
                                  };

                                  final res = isEdit
                                      ? await http.put(
                                          Uri.parse('${AppConfig.apiUrl}/admin/promotions'),
                                          headers: {
                                            ...ref.read(authRepositoryProvider).authHeaders,
                                            'Content-Type': 'application/json',
                                          },
                                          body: jsonEncode(payload),
                                        )
                                      : await http.post(
                                          Uri.parse('${AppConfig.apiUrl}/admin/promotions'),
                                          headers: {
                                            ...ref.read(authRepositoryProvider).authHeaders,
                                            'Content-Type': 'application/json',
                                          },
                                          body: jsonEncode(payload),
                                        );

                                  if (res.statusCode == 200 || res.statusCode == 201) {
                                    if (mounted && context.mounted) {
                                      Navigator.pop(context);
                                      _fetchPromotions();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(isEdit ? 'Coupon updated!' : 'Coupon created!')),
                                      );
                                    }
                                  }
                                } catch (e) {
                                  debugPrint('Error saving promo: $e');
                                } finally {
                                  setDialogState(() => isSaving = false);
                                }
                              },
                              child: isSaving
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : Text(
                                      isEdit ? 'Save Coupon' : 'Create Voucher',
                                      style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, String hint, {bool isNumber = false, bool isUpper = false, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF334155))),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          textCapitalization: isUpper ? TextCapitalization.characters : TextCapitalization.none,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          style: GoogleFonts.outfit(fontSize: 13.5),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF94A3B8)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  }

  void _showTypeFilterSheet() {
    final options = [
      {'key': 'all', 'label': 'All Coupons', 'icon': Icons.confirmation_number_outlined, 'color': const Color(0xFF64748B)},
      {'key': 'percentage', 'label': 'Percentage (% OFF)', 'icon': Icons.percent_rounded, 'color': const Color(0xFF16A34A)},
      {'key': 'fixed', 'label': 'Flat Amount (₹ OFF)', 'icon': Icons.currency_rupee_rounded, 'color': const Color(0xFFD97706)},
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (modalCtx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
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
              const SizedBox(height: 14),
              Text(
                'Filter by Discount Type',
                style: GoogleFonts.quicksand(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 10),
              ...options.map((opt) {
                final key = opt['key'] as String;
                final label = opt['label'] as String;
                final icon = opt['icon'] as IconData;
                final color = opt['color'] as Color;
                final isSelected = _selectedType == key;

                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 19),
                  ),
                  title: Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? const Color(0xFF185B3A) : const Color(0xFF0F172A),
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 20)
                      : null,
                  onTap: () {
                    setState(() => _selectedType = key);
                    Navigator.pop(modalCtx);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(adminPromotionsLoadingProvider);
    final promotions = ref.watch(adminPromotionsListProvider);
    final q = _searchQuery.trim().toLowerCase();
    final filteredPromos = promotions.where((promo) {
      final type = (promo['discount_type'] ?? 'percentage').toString().toLowerCase();
      if (_selectedType == 'percentage' && type != 'percentage') return false;
      if (_selectedType == 'fixed' && type == 'percentage') return false;
      if (q.isEmpty) return true;
      final code = (promo['code'] ?? '').toString().toLowerCase();
      final title = (promo['title'] ?? '').toString().toLowerCase();
      final desc = (promo['description'] ?? '').toString().toLowerCase();
      return code.contains(q) || title.contains(q) || desc.contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        title: Text(
          'Manage Promotions',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF185B3A),
        foregroundColor: Colors.white,
        elevation: 3,
        onPressed: () => _showPromotionDialog(),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded, size: 19, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (val) => setState(() => _searchQuery = val),
                            style: GoogleFonts.outfit(fontSize: 13.5, color: const Color(0xFF0F172A)),
                            decoration: InputDecoration(
                              hintText: 'Search promo code or title...',
                              hintStyle: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF94A3B8)),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: _showTypeFilterSheet,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: _selectedType != 'all' ? const Color(0xFF185B3A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _selectedType != 'all' ? const Color(0xFF185B3A) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: _selectedType != 'all' ? Colors.white : const Color(0xFF334155),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Type',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: _selectedType != 'all' ? Colors.white : const Color(0xFF334155),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF185B3A)))
                : filteredPromos.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFDCFCE7),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  q.isNotEmpty || _selectedType != 'all'
                                      ? Icons.search_off_rounded
                                      : Icons.confirmation_number_outlined,
                                  size: 36,
                                  color: const Color(0xFF185B3A),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                q.isNotEmpty || _selectedType != 'all'
                                    ? 'No Matching Promo Codes'
                                    : 'No Promo Codes Yet',
                                style: GoogleFonts.quicksand(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                q.isNotEmpty || _selectedType != 'all'
                                    ? 'Try clearing your search or filter.'
                                    : 'Tap + to create a new promo code.',
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        color: const Color(0xFF185B3A),
                        onRefresh: _fetchPromotions,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                          itemCount: filteredPromos.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final promo = filteredPromos[index];
                            final code = (promo['code'] ?? 'CODE').toString();
                            final title = (promo['title'] ?? '').toString();
                            final desc = (promo['description'] ?? '').toString();
                            final discount = promo['discount_value'] ?? promo['discount_percent'] ?? '20';
                            final isPct = (promo['discount_type'] ?? 'percentage') == 'percentage';
                            final minSpend = promo['min_order_amount'] ?? 0;

                            return Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                onTap: () => _showPromotionDialog(promo: promo),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFDCFCE7),
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: const Color(0xFF86EFAC)),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.sell_rounded, color: Color(0xFF16A34A), size: 13),
                                                const SizedBox(width: 4),
                                                Text(
                                                  code,
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: const Color(0xFF16A34A),
                                                    letterSpacing: 0.6,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEF3C7),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              isPct ? '$discount% OFF' : '₹$discount OFF',
                                              style: GoogleFonts.outfit(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: const Color(0xFFD97706),
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          PopupMenuButton<String>(
                                            padding: EdgeInsets.zero,
                                            position: PopupMenuPosition.under,
                                            offset: const Offset(0, 6),
                                            constraints: const BoxConstraints(minWidth: 132),
                                            icon: const Icon(
                                              Icons.more_vert_rounded,
                                              color: Color(0xFF64748B),
                                              size: 20,
                                            ),
                                            color: Colors.white,
                                            elevation: 4,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                                            ),
                                            onSelected: (value) {
                                              if (value == 'edit') {
                                                _showPromotionDialog(promo: promo);
                                              } else if (value == 'delete') {
                                                _deletePromotion(promo['id']);
                                              }
                                            },
                                            itemBuilder: (_) => [
                                              PopupMenuItem(
                                                height: 38,
                                                value: 'edit',
                                                child: Row(
                                                  children: [
                                                    const Icon(Icons.edit_outlined, size: 17, color: Color(0xFF185B3A)),
                                                    const SizedBox(width: 10),
                                                    Text(
                                                      'Edit',
                                                      style: GoogleFonts.outfit(
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w600,
                                                        color: const Color(0xFF0F172A),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              PopupMenuItem(
                                                height: 38,
                                                value: 'delete',
                                                child: Row(
                                                  children: [
                                                    const Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFFEF4444)),
                                                    const SizedBox(width: 10),
                                                    Text(
                                                      'Delete',
                                                      style: GoogleFonts.outfit(
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w600,
                                                        color: const Color(0xFFEF4444),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        title,
                                        style: GoogleFonts.outfit(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF0F172A),
                                        ),
                                      ),
                                      if (desc.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          desc,
                                          style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                                        ),
                                      ],
                                      const SizedBox(height: 8),
                                      Text(
                                        'Min spend: ₹$minSpend',
                                        style: GoogleFonts.outfit(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// Retain alias for backward compatibility
typedef ManagePromotionsPage = PromotionsPage;
