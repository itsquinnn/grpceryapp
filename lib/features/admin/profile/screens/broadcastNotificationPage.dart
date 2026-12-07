import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/features/admin/profile/widgets/create_broadcast_sheet.dart';

class BroadcastNotificationPage extends ConsumerStatefulWidget {
  const BroadcastNotificationPage({super.key});

  @override
  ConsumerState<BroadcastNotificationPage> createState() => _BroadcastNotificationPageState();
}

class _BroadcastNotificationPageState extends ConsumerState<BroadcastNotificationPage> {
  final List<Map<String, dynamic>> _broadcasts = [
    {
      'id': 'bc-1',
      'title': 'Weekend Fresh Produce Deal',
      'body': 'Get 15% off on all fresh vegetables & organic fruits this weekend!',
      'type': 'promo',
      'created_at': '2 days ago',
      'recipients': 'All Registered Users',
    },
    {
      'id': 'bc-2',
      'title': 'Express 15-Min Delivery Active',
      'body': 'Fast delivery is now available across all store zones.',
      'type': 'system',
      'created_at': '5 days ago',
      'recipients': 'All Registered Users',
    },
  ];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadBroadcasts();
    });
  }

  Future<void> _loadBroadcasts() async {
    try {
      final res = await http.get(
        Uri.parse('${AppConfig.apiUrl}/notifications?is_global=true'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (res.statusCode == 200 && mounted) {
        final decoded = jsonDecode(res.body);
        final list = decoded is List
            ? decoded
            : (decoded['notifications'] ?? decoded['data'] ?? []);
        if (list is List && list.isNotEmpty) {
          setState(() {
            _broadcasts
              ..clear()
              ..addAll(list.map((e) => Map<String, dynamic>.from(e as Map)));
            _isLoading = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('Error fetching broadcasts: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _openCreateBroadcastSheet() async {
    final created = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const CreateBroadcastSheet(),
    );
    if (created != null && mounted) {
      setState(() => _broadcasts.insert(0, created));
    }
  }

  Color _typeBgColor(String type) {
    switch (type) {
      case 'promo':
        return AppColors.warningSoft;
      case 'order':
        return AppColors.primaryMint;
      case 'alert':
        return AppColors.dangerSoft;
      default:
        return AppColors.infoSoft;
    }
  }

  Color _typeTextColor(String type) {
    switch (type) {
      case 'promo':
        return AppColors.warning;
      case 'order':
        return AppColors.success;
      case 'alert':
        return AppColors.danger;
      default:
        return AppColors.info;
    }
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
          'Broadcast Notifications',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateBroadcastSheet,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _broadcasts.isEmpty
              ? const AppEmptyState(
                  icon: Icons.notifications_active_outlined,
                  title: 'No Broadcasts Yet',
                  subtitle: 'Tap + to send a notification to all users at once.',
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadBroadcasts,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                    itemCount: _broadcasts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final item = _broadcasts[index];
                      final title = (item['title'] ?? 'Announcement').toString();
                      final body = (item['body'] ?? '').toString();
                      final type = (item['type'] ?? 'system').toString().toLowerCase();
                      final createdAt = (item['created_at'] ?? 'Just now').toString();

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: _typeBgColor(type),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    type.toUpperCase(),
                                    style: GoogleFonts.outfit(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: _typeTextColor(type),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  createdAt,
                                  style: GoogleFonts.outfit(fontSize: 11.5, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              title,
                              style: GoogleFonts.outfit(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (body.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                body,
                                style: GoogleFonts.outfit(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.group_outlined, size: 14, color: AppColors.primary),
                                const SizedBox(width: 5),
                                Text(
                                  'Sent to All Registered Users',
                                  style: GoogleFonts.outfit(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
