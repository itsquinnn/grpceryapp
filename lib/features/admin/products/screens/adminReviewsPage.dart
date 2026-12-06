import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/widgets/skeletonImage.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';

class AdminReviewsPage extends ConsumerStatefulWidget {
  const AdminReviewsPage({super.key});

  @override
  ConsumerState<AdminReviewsPage> createState() => _AdminReviewsPageState();
}

class _AdminReviewsPageState extends ConsumerState<AdminReviewsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _reviews = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchReviews();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _extractReplies(Map<String, dynamic> review) {
    final rawReplies = review['replies'];
    if (rawReplies is List && rawReplies.isNotEmpty) {
      return rawReplies.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    final legacyReply = (review['admin_reply'] ?? '').toString().trim();
    if (legacyReply.isNotEmpty) {
      return [
        {
          'id': 'legacy-${review['id']}',
          'sender_role': 'admin',
          'sender_name': 'Dovan Store',
          'message': legacyReply,
          'created_at': 'Replied',
        },
      ];
    }
    return [];
  }

  bool _needsReply(Map<String, dynamic> review) {
    if (review['is_locked'] == true) return false;
    final replies = _extractReplies(review);
    if (replies.isEmpty) return true;
    final lastRole = (replies.last['sender_role'] ?? 'admin').toString().toLowerCase();
    return lastRole != 'admin';
  }

  Future<void> _fetchReviews() async {
    if (_reviews.isEmpty && mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final res = await http.get(
        Uri.parse('${AppConfig.apiUrl}/admin/reviews'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (res.statusCode == 200 && mounted) {
        final decoded = jsonDecode(res.body);
        final list = decoded is List
            ? decoded
            : (decoded['reviews'] ?? decoded['data'] ?? []);
        if (list is List && list.isNotEmpty) {
          setState(() {
            _reviews = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
            _isLoading = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('Error fetching reviews: $e');
    }

    if (mounted) {
      setState(() {
        if (_reviews.isEmpty) {
          _reviews = AdminMockData.reviews
              .map((e) => {
                    ...Map<String, dynamic>.from(e),
                    'replies': _extractReplies(e),
                  })
              .toList();
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _addReply(Map<String, dynamic> review, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final id = review['id'];
    final newReply = {
      'id': 'rep-${DateTime.now().millisecondsSinceEpoch}',
      'sender_role': 'admin',
      'sender_name': 'Dovan Store',
      'message': trimmed,
      'created_at': 'Just now',
    };

    setState(() {
      final idx = _reviews.indexWhere((r) => r['id'] == id);
      if (idx != -1) {
        final updatedReplies = [..._extractReplies(_reviews[idx]), newReply];
        _reviews[idx] = {
          ..._reviews[idx],
          'replies': updatedReplies,
          'admin_reply': trimmed,
        };
      }
    });

    try {
      await http.post(
        Uri.parse('${AppConfig.apiUrl}/admin/reviews/reply'),
        headers: {
          ...ref.read(authRepositoryProvider).authHeaders,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'review_id': id, 'message': trimmed, 'sender_role': 'admin'}),
      );
    } catch (e) {
      debugPrint('Error sending review reply: $e');
    }

    if (mounted) {
      AppToast.success(context, 'Reply sent');
    }
  }

  Future<void> _toggleLockReview(Map<String, dynamic> review) async {
    final id = review['id'];
    final nextLocked = !(review['is_locked'] == true);

    setState(() {
      final idx = _reviews.indexWhere((r) => r['id'] == id);
      if (idx != -1) {
        _reviews[idx] = {..._reviews[idx], 'is_locked': nextLocked};
      }
    });

    try {
      await http.patch(
        Uri.parse('${AppConfig.apiUrl}/admin/reviews'),
        headers: {
          ...ref.read(authRepositoryProvider).authHeaders,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'id': id, 'is_locked': nextLocked}),
      );
    } catch (e) {
      debugPrint('Error updating review lock state: $e');
    }

    if (mounted) {
      AppToast.info(
        context,
        nextLocked ? 'Thread closed — customer replies disabled' : 'Thread reopened',
      );
    }
  }

  Future<void> _deleteReview(Map<String, dynamic> review) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Review?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text(
          'Remove this review and all its replies from "${review['product_title'] ?? 'Product'}"?',
          style: GoogleFonts.outfit(fontSize: 13.5, color: const Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final id = review['id'];
    setState(() {
      _reviews.removeWhere((r) => r['id'] == id);
    });

    try {
      await http.delete(
        Uri.parse('${AppConfig.apiUrl}/admin/reviews?id=$id'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
    } catch (e) {
      debugPrint('Error deleting review: $e');
    }

    if (mounted) {
      AppToast.success(context, 'Review deleted');
    }
  }

  void _openThreadSheet(Map<String, dynamic> review) {
    final replyCtrl = TextEditingController();
    const quickReplies = [
      'Thank you for your feedback!',
      'Sorry for the inconvenience. We will improve this.',
      'Glad you loved it! Hope to serve you again soon.',
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final currentReview = _reviews.firstWhere(
            (r) => r['id'] == review['id'],
            orElse: () => review,
          );
          final replies = _extractReplies(currentReview);
          final isLocked = currentReview['is_locked'] == true;
          final rating = int.tryParse((currentReview['rating'] ?? 5).toString()) ?? 5;

          return SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Review Thread',
                                  style: GoogleFonts.quicksand(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                Text(
                                  (currentReview['product_title'] ?? 'Product').toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              _toggleLockReview(currentReview);
                              setSheetState(() {});
                            },
                            icon: Icon(
                              isLocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                              size: 16,
                              color: isLocked ? const Color(0xFF185B3A) : const Color(0xFF64748B),
                            ),
                            label: Text(
                              isLocked ? 'Reopen' : 'Close Thread',
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isLocked ? const Color(0xFF185B3A) : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(16),
                        children: [
                          // Original Review Pinned Card
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        (currentReview['user_name'] ?? 'Customer').toString(),
                                        style: GoogleFonts.outfit(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF0F172A),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEF3C7),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.star_rounded, size: 13, color: Color(0xFFD97706)),
                                          const SizedBox(width: 2),
                                          Text(
                                            '$rating.0',
                                            style: GoogleFonts.outfit(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFFD97706),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  (currentReview['comment'] ?? '').toString(),
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    color: const Color(0xFF334155),
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (replies.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: Text(
                                  'No replies yet. Send the first store response below.',
                                  style: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF94A3B8)),
                                ),
                              ),
                            )
                          else
                            ...replies.map((rep) {
                              final isAdmin = (rep['sender_role'] ?? 'admin').toString().toLowerCase() == 'admin';
                              final senderName = (rep['sender_name'] ?? (isAdmin ? 'Dovan Store' : 'Customer')).toString();
                              final msg = (rep['message'] ?? '').toString();
                              final time = (rep['created_at'] ?? '').toString();

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Align(
                                  alignment: isAdmin ? Alignment.centerRight : Alignment.centerLeft,
                                  child: Container(
                                    constraints: BoxConstraints(maxWidth: MediaQuery.of(ctx).size.width * 0.78),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isAdmin ? const Color(0xFFF0FDF4) : Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isAdmin ? const Color(0xFFBBF7D0) : const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              isAdmin ? 'Store Reply' : senderName,
                                              style: GoogleFonts.outfit(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: isAdmin ? const Color(0xFF15803D) : const Color(0xFF2563EB),
                                              ),
                                            ),
                                            if (time.isNotEmpty) ...[
                                              const SizedBox(width: 6),
                                              Text(
                                                '• $time',
                                                style: GoogleFonts.outfit(fontSize: 10.5, color: const Color(0xFF94A3B8)),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          msg,
                                          style: GoogleFonts.outfit(
                                            fontSize: 13,
                                            color: const Color(0xFF1E293B),
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    if (isLocked)
                      Container(
                        width: double.infinity,
                        color: const Color(0xFFF8FAFC),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            const Icon(Icons.lock_outline_rounded, size: 18, color: Color(0xFF64748B)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'This review thread is closed. Replies are disabled.',
                                style: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF64748B)),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                _toggleLockReview(currentReview);
                                setSheetState(() {});
                              },
                              child: Text(
                                'Reopen',
                                style: GoogleFonts.outfit(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF185B3A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 30,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: quickReplies.length,
                                separatorBuilder: (_, _) => const SizedBox(width: 6),
                                itemBuilder: (_, i) => GestureDetector(
                                  onTap: () {
                                    replyCtrl.text = quickReplies[i];
                                    replyCtrl.selection = TextSelection.fromPosition(
                                      TextPosition(offset: replyCtrl.text.length),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      quickReplies[i],
                                      style: GoogleFonts.outfit(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF475569),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: replyCtrl,
                                    minLines: 1,
                                    maxLines: 3,
                                    style: GoogleFonts.outfit(fontSize: 13.5, color: const Color(0xFF0F172A)),
                                    decoration: InputDecoration(
                                      hintText: 'Write a reply...',
                                      hintStyle: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF94A3B8)),
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Color(0xFF185B3A), width: 1.5),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  height: 44,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF185B3A),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 14),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: () async {
                                      final text = replyCtrl.text.trim();
                                      if (text.isEmpty) return;
                                      replyCtrl.clear();
                                      await _addReply(currentReview, text);
                                      setSheetState(() {});
                                    },
                                    child: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showStatusSheet() {
    final options = [
      {'key': 'all', 'label': 'All Reviews', 'icon': Icons.rate_review_outlined, 'color': const Color(0xFF64748B)},
      {'key': 'unreplied', 'label': 'Needs Reply', 'icon': Icons.mark_chat_unread_outlined, 'color': const Color(0xFFD97706)},
      {'key': 'replied', 'label': 'Replied', 'icon': Icons.mark_chat_read_outlined, 'color': const Color(0xFF16A34A)},
      {'key': 'low', 'label': 'Low Rating (1-3★)', 'icon': Icons.star_half_rounded, 'color': const Color(0xFFE11D48)},
      {'key': 'locked', 'label': 'Closed Threads', 'icon': Icons.lock_outline_rounded, 'color': const Color(0xFF475569)},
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
                'Filter Reviews',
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
                final isSelected = _statusFilter == key;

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
                    setState(() => _statusFilter = key);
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
    final q = _searchQuery.trim().toLowerCase();
    final filtered = _reviews.where((r) {
      final needsReply = _needsReply(r);
      final isLocked = r['is_locked'] == true;
      final rating = int.tryParse((r['rating'] ?? 5).toString()) ?? 5;

      if (_statusFilter == 'unreplied' && !needsReply) return false;
      if (_statusFilter == 'replied' && (needsReply || isLocked || _extractReplies(r).isEmpty)) return false;
      if (_statusFilter == 'low' && rating > 3) return false;
      if (_statusFilter == 'locked' && !isLocked) return false;

      if (q.isEmpty) return true;
      final product = (r['product_title'] ?? '').toString().toLowerCase();
      final user = (r['user_name'] ?? '').toString().toLowerCase();
      final comment = (r['comment'] ?? '').toString().toLowerCase();
      return product.contains(q) || user.contains(q) || comment.contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        title: Text(
          'Customer Reviews',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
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
                              hintText: 'Search product, customer or review...',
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
                  onTap: _showStatusSheet,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: _statusFilter != 'all' ? const Color(0xFF185B3A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _statusFilter != 'all' ? const Color(0xFF185B3A) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: _statusFilter != 'all' ? Colors.white : const Color(0xFF334155),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Status',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: _statusFilter != 'all' ? Colors.white : const Color(0xFF334155),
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
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF185B3A)))
                : filtered.isEmpty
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
                                child: const Icon(
                                  Icons.rate_review_outlined,
                                  size: 36,
                                  color: Color(0xFF185B3A),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'No Reviews Found',
                                style: GoogleFonts.quicksand(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Customer product reviews will appear here.',
                                style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        color: const Color(0xFF185B3A),
                        onRefresh: _fetchReviews,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final review = filtered[index];
                            final productTitle = (review['product_title'] ?? 'Product').toString();
                            final productImage = (review['product_image'] ?? '').toString();
                            final userName = (review['user_name'] ?? 'Customer').toString();
                            final comment = (review['comment'] ?? '').toString();
                            final createdAt = (review['created_at'] ?? '').toString();
                            final rating = int.tryParse((review['rating'] ?? 5).toString()) ?? 5;
                            final replies = _extractReplies(review);
                            final isLocked = review['is_locked'] == true;
                            final lastReply = replies.isNotEmpty ? replies.last : null;
                            final lastFromCustomer =
                                lastReply != null && (lastReply['sender_role'] ?? '').toString().toLowerCase() == 'customer';

                            late final String statusLabel;
                            late final Color statusBg;
                            late final Color statusColor;
                            if (isLocked) {
                              statusLabel = 'Closed';
                              statusBg = const Color(0xFFF1F5F9);
                              statusColor = const Color(0xFF64748B);
                            } else if (lastFromCustomer) {
                              statusLabel = 'Customer Replied';
                              statusBg = const Color(0xFFEFF6FF);
                              statusColor = const Color(0xFF2563EB);
                            } else if (replies.isEmpty) {
                              statusLabel = 'Needs Reply';
                              statusBg = const Color(0xFFFEF3C7);
                              statusColor = const Color(0xFFD97706);
                            } else {
                              statusLabel = 'Replied';
                              statusBg = const Color(0xFFDCFCE7);
                              statusColor = const Color(0xFF16A34A);
                            }

                            return Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                onTap: () => _openThreadSheet(review),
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
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: SizedBox(
                                              width: 44,
                                              height: 44,
                                              child: SkeletonImage(imageUrl: productImage, fit: BoxFit.cover),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  productTitle,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w700,
                                                    color: const Color(0xFF0F172A),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  createdAt.isNotEmpty ? '$userName • $createdAt' : userName,
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 11.5,
                                                    color: const Color(0xFF64748B),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEF3C7),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.star_rounded, size: 13, color: Color(0xFFD97706)),
                                                const SizedBox(width: 3),
                                                Text(
                                                  '$rating.0',
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: const Color(0xFFD97706),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          PopupMenuButton<String>(
                                            padding: EdgeInsets.zero,
                                            position: PopupMenuPosition.under,
                                            offset: const Offset(0, 6),
                                            constraints: const BoxConstraints(minWidth: 148),
                                            icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF64748B), size: 19),
                                            color: Colors.white,
                                            elevation: 4,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                                            ),
                                            onSelected: (value) {
                                              if (value == 'thread') {
                                                _openThreadSheet(review);
                                              } else if (value == 'lock') {
                                                _toggleLockReview(review);
                                              } else if (value == 'delete') {
                                                _deleteReview(review);
                                              }
                                            },
                                            itemBuilder: (_) => [
                                              PopupMenuItem(
                                                height: 38,
                                                value: 'thread',
                                                child: Row(
                                                  children: [
                                                    const Icon(Icons.forum_outlined, size: 17, color: Color(0xFF185B3A)),
                                                    const SizedBox(width: 10),
                                                    Text('Open Thread', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600)),
                                                  ],
                                                ),
                                              ),
                                              PopupMenuItem(
                                                height: 38,
                                                value: 'lock',
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      isLocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                                                      size: 17,
                                                      color: const Color(0xFF475569),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Text(
                                                      isLocked ? 'Reopen Replies' : 'Close Replies',
                                                      style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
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
                                      if (comment.isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        Text(
                                          comment,
                                          style: GoogleFonts.outfit(
                                            fontSize: 13,
                                            color: const Color(0xFF334155),
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                      if (lastReply != null) ...[
                                        const SizedBox(height: 8),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: lastFromCustomer ? const Color(0xFFF8FAFC) : const Color(0xFFF0FDF4),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: lastFromCustomer ? const Color(0xFFE2E8F0) : const Color(0xFFBBF7D0),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                lastFromCustomer ? Icons.subdirectory_arrow_right_rounded : Icons.storefront_outlined,
                                                size: 15,
                                                color: lastFromCustomer ? const Color(0xFF2563EB) : const Color(0xFF15803D),
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  '${lastFromCustomer ? userName : 'Store'}: ${lastReply['message'] ?? ''}',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 12,
                                                    color: lastFromCustomer ? const Color(0xFF334155) : const Color(0xFF166534),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: statusBg,
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              statusLabel,
                                              style: GoogleFonts.outfit(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: statusColor,
                                              ),
                                            ),
                                          ),
                                          if (replies.isNotEmpty) ...[
                                            const SizedBox(width: 8),
                                            Text(
                                              '${replies.length} ${replies.length == 1 ? 'reply' : 'replies'}',
                                              style: GoogleFonts.outfit(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF64748B),
                                              ),
                                            ),
                                          ],
                                          const Spacer(),
                                          ElevatedButton.icon(
                                            onPressed: () => _openThreadSheet(review),
                                            icon: Icon(
                                              replies.isEmpty ? Icons.reply_rounded : Icons.forum_outlined,
                                              size: 15,
                                              color: Colors.white,
                                            ),
                                            label: Text(
                                              replies.isEmpty ? 'Reply' : 'View Thread',
                                              style: GoogleFonts.outfit(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFF185B3A),
                                              elevation: 0,
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            ),
                                          ),
                                        ],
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
