import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/core/widgets/app_filter_button.dart';
import 'package:app/core/widgets/app_filter_sheet.dart';
import 'package:app/core/widgets/app_search_bar.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/admin/products/widgets/admin_review_card.dart';
import 'package:app/features/admin/products/widgets/review_thread_sheet.dart';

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
        final list = decoded is List ? decoded : (decoded['reviews'] ?? decoded['data'] ?? []);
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
                    'replies': extractReviewReplies(e),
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
        final updatedReplies = [...extractReviewReplies(_reviews[idx]), newReply];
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

    if (mounted) AppToast.success(context, 'Reply sent');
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
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete Review?',
      message: 'Remove this review and all its replies from "${review['product_title'] ?? 'Product'}"?',
      confirmLabel: 'Delete',
      confirmColor: const Color(0xFFEF4444),
    );
    if (!confirmed) return;

    final id = review['id'];
    setState(() => _reviews.removeWhere((r) => r['id'] == id));

    try {
      await http.delete(
        Uri.parse('${AppConfig.apiUrl}/admin/reviews?id=$id'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
    } catch (e) {
      debugPrint('Error deleting review: $e');
    }

    if (mounted) AppToast.success(context, 'Review deleted');
  }

  void _openThreadSheet(Map<String, dynamic> review) {
    showReviewThreadSheet(
      context,
      getCurrentReview: () => _reviews.firstWhere(
        (r) => r['id'] == review['id'],
        orElse: () => review,
      ),
      onAddReply: _addReply,
      onToggleLock: _toggleLockReview,
    );
  }

  void _showStatusSheet() {
    showAppFilterSheet(
      context,
      title: 'Filter Reviews',
      selectedKey: _statusFilter,
      options: const [
        AppFilterOption(
          key: 'all',
          label: 'All Reviews',
          icon: Icons.rate_review_outlined,
          color: Color(0xFF64748B),
        ),
        AppFilterOption(
          key: 'unreplied',
          label: 'Needs Reply',
          icon: Icons.mark_chat_unread_outlined,
          color: AppColors.warning,
        ),
        AppFilterOption(
          key: 'replied',
          label: 'Replied',
          icon: Icons.mark_chat_read_outlined,
          color: AppColors.success,
        ),
        AppFilterOption(
          key: 'low',
          label: 'Low Rating (1-3★)',
          icon: Icons.star_half_rounded,
          color: Color(0xFFE11D48),
        ),
        AppFilterOption(
          key: 'locked',
          label: 'Closed Threads',
          icon: Icons.lock_outline_rounded,
          color: AppColors.textSecondary,
        ),
      ],
      onSelected: (key) => setState(() => _statusFilter = key),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = _reviews.where((r) {
      final needsReply = reviewNeedsReply(r);
      final isLocked = r['is_locked'] == true;
      final rating = int.tryParse((r['rating'] ?? 5).toString()) ?? 5;

      if (_statusFilter == 'unreplied' && !needsReply) return false;
      if (_statusFilter == 'replied' && (needsReply || isLocked || extractReviewReplies(r).isEmpty)) return false;
      if (_statusFilter == 'low' && rating > 3) return false;
      if (_statusFilter == 'locked' && !isLocked) return false;

      if (q.isEmpty) return true;
      final product = (r['product_title'] ?? '').toString().toLowerCase();
      final user = (r['user_name'] ?? '').toString().toLowerCase();
      final comment = (r['comment'] ?? '').toString().toLowerCase();
      return product.contains(q) || user.contains(q) || comment.contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Customer Reviews',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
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
                  child: AppSearchBar(
                    controller: _searchCtrl,
                    hintText: 'Search product, customer or review...',
                    query: _searchQuery,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    onClear: () {
                      _searchCtrl.clear();
                      setState(() => _searchQuery = '');
                    },
                  ),
                ),
                const SizedBox(width: 10),
                AppFilterButton(
                  label: 'Status',
                  isActive: _statusFilter != 'all',
                  onTap: _showStatusSheet,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : filtered.isEmpty
                    ? const AppEmptyState(
                        icon: Icons.rate_review_outlined,
                        title: 'No Reviews Found',
                        subtitle: 'Customer product reviews will appear here.',
                      )
                    : RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: _fetchReviews,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final review = filtered[index];
                            return AdminReviewCard(
                              review: review,
                              onOpenThread: () => _openThreadSheet(review),
                              onToggleLock: () => _toggleLockReview(review),
                              onDelete: () => _deleteReview(review),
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
