import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/admin/tickets/providers/adminTicketProviders.dart';
import 'package:app/features/admin/tickets/widgets/adminTicketCard.dart';
import 'package:app/features/admin/tickets/widgets/admin_ticket_filters.dart';
import 'package:app/features/admin/tickets/widgets/admin_ticket_skeleton.dart';

class TicketsPage extends ConsumerStatefulWidget {
  const TicketsPage({super.key});

  @override
  ConsumerState<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends ConsumerState<TicketsPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  late final AnimationController _shimmerCtrl;
  late final Animation<double> _shimmerAnim;

  static const _cacheKey = 'admin_tickets_cache_v1';

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _shimmerAnim = Tween<double>(begin: 0.25, end: 0.85).animate(
      CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut),
    );
    _loadCacheThenFetch();
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCacheThenFetch() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_cacheKey);
      if (cached != null && cached.isNotEmpty) {
        final List<dynamic> cachedList = jsonDecode(cached);
        if (mounted && cachedList.isNotEmpty) {
          ref.read(adminTicketsListProvider.notifier).state = cachedList;
          ref.read(adminTicketsLoadingProvider.notifier).state = false;
          _fetchFreshTickets(silent: true);
          return;
        }
      }
    } catch (_) {}
    _fetchFreshTickets(silent: false);
  }

  Future<void> _fetchFreshTickets({bool silent = false}) async {
    if (!silent && mounted) ref.read(adminTicketsLoadingProvider.notifier).state = true;
    if (silent && mounted) ref.read(adminTicketsFetchingFreshProvider.notifier).state = true;

    try {
      final headers = ref.read(authRepositoryProvider).authHeaders;
      final results = await Future.wait([
        http.get(Uri.parse('${AppConfig.apiUrl}/tickets'), headers: headers),
        http.get(Uri.parse('${AppConfig.apiUrl}/admin/users'), headers: headers),
      ]);

      final ticketsRes = results[0];
      final usersRes = results[1];

      final Map<String, Map<String, dynamic>> userMap = {};
      if (usersRes.statusCode == 200) {
        final uData = jsonDecode(usersRes.body);
        final uList = uData is List ? uData : (uData['data'] ?? uData['users'] ?? []);
        if (uList is List) {
          for (final u in uList) {
            if (u is Map) {
              final uid = (u['id'] ?? u['account_id'] ?? u['user_id'])?.toString();
              if (uid != null && uid.isNotEmpty) userMap[uid] = Map<String, dynamic>.from(u);
              final aid = u['account_id']?.toString();
              if (aid != null && aid.isNotEmpty) userMap[aid] = Map<String, dynamic>.from(u);
            }
          }
        }
      }

      if (ticketsRes.statusCode == 200) {
        final data = jsonDecode(ticketsRes.body);
        final list = data['tickets'] ?? data['data'] ?? [];
        if (list is List) {
          final enriched = list.map((t) {
            if (t is! Map) return t;
            final map = Map<String, dynamic>.from(t);
            final accId = (map['account_id'] ?? map['user_id'])?.toString();
            final userInfo = accId != null ? userMap[accId] : null;

            final existingName = map['customer_name']?.toString();
            final existingEmail = map['customer_email']?.toString();
            final existingPhone = map['customer_phone']?.toString();

            final name = (existingName != null &&
                    existingName.isNotEmpty &&
                    existingName.toLowerCase() != 'customer')
                ? existingName
                : (userInfo?['name'] ?? userInfo?['username'] ?? 'Customer');
            final email = (existingEmail != null && existingEmail.isNotEmpty)
                ? existingEmail
                : (userInfo?['email'] ?? '');
            String phone = (existingPhone != null && existingPhone.isNotEmpty)
                ? existingPhone
                : (userInfo?['phone'] ?? '');
            if (phone.isEmpty) {
              final msg = (map['message'] ?? '').toString();
              final match = RegExp(r'(\b98\d{8}\b|\b97\d{8}\b|\b\d{10}\b)').firstMatch(msg);
              if (match != null) phone = match.group(1) ?? '';
            }
            map['customer_name'] = name;
            map['customer_email'] = email;
            map['customer_phone'] = phone;
            return map;
          }).toList();

          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(_cacheKey, jsonEncode(enriched));
          } catch (_) {}

          if (mounted) {
            final currentTickets = ref.read(adminTicketsListProvider);
            final List<dynamic> updatedList;
            if (silent && currentTickets.isNotEmpty) {
              final existingIds = <String, bool>{};
              for (final t in currentTickets) {
                final id = t['id']?.toString();
                if (id != null) existingIds[id] = true;
              }
              final newOnes = enriched
                  .where((t) => !existingIds.containsKey(t['id']?.toString()))
                  .toList();
              final updatedMap = <String, dynamic>{};
              for (final t in enriched) {
                final id = t['id']?.toString();
                if (id != null) updatedMap[id] = t;
              }
              updatedList = [
                ...newOnes,
                ...currentTickets.map((t) => updatedMap[t['id']?.toString()] ?? t),
              ];
            } else {
              updatedList = enriched;
            }
            ref.read(adminTicketsListProvider.notifier).state = updatedList;
            ref.read(adminTicketsLoadingProvider.notifier).state = false;
            ref.read(adminTicketsFetchingFreshProvider.notifier).state = false;
          }
          return;
        }
      }

      if (mounted) {
        ref.read(adminTicketsLoadingProvider.notifier).state = false;
        ref.read(adminTicketsFetchingFreshProvider.notifier).state = false;
      }
    } catch (e) {
      debugPrint('[TicketsPage] error: $e');
      if (mounted) {
        ref.read(adminTicketsLoadingProvider.notifier).state = false;
        ref.read(adminTicketsFetchingFreshProvider.notifier).state = false;
      }
    }
  }

  Future<void> _fetchTickets({bool silent = false}) => _fetchFreshTickets(silent: silent);

  Future<void> _updateTicketStatus(String id, String newStatus) async {
    HapticFeedback.mediumImpact();

    final tickets = List<dynamic>.from(ref.read(adminTicketsListProvider));
    final index = tickets.indexWhere((t) => t['id'] == id);
    if (index == -1) return;
    final oldStatus = tickets[index]['status'];

    final updatedTicket = Map<String, dynamic>.from(tickets[index]);
    updatedTicket['status'] = newStatus;
    if (newStatus == 'Resolved' || newStatus == 'Closed') {
      updatedTicket['resolved_at'] = DateTime.now().toIso8601String();
    }
    tickets[index] = updatedTicket;
    ref.read(adminTicketsListProvider.notifier).state = tickets;

    void rollbackStatus() {
      if (!mounted) return;
      final rollback = List<dynamic>.from(ref.read(adminTicketsListProvider));
      final idx = rollback.indexWhere((t) => t['id'] == id);
      if (idx != -1) {
        final t = Map<String, dynamic>.from(rollback[idx]);
        t['status'] = oldStatus;
        rollback[idx] = t;
        ref.read(adminTicketsListProvider.notifier).state = rollback;
      }
    }

    try {
      final headers = ref.read(authRepositoryProvider).authHeaders;
      final res = await http.patch(
        Uri.parse('${AppConfig.apiUrl}/tickets'),
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'id': id, 'status': newStatus}),
      );

      if (res.statusCode == 200) {
        if (mounted) {
          AppToast.success(context, 'Ticket status updated to $newStatus');
          _fetchTickets(silent: true);
        }
      } else {
        rollbackStatus();
        if (mounted) {
          AppToast.error(context, 'Failed to update ticket status. Reverted.');
        }
      }
    } catch (e) {
      debugPrint('[TicketsPage] update error: $e');
      rollbackStatus();
    }
  }

  int _getCountForFilter(List<dynamic> tickets, String filter) {
    if (filter == 'All') return tickets.length;
    return tickets.where((t) {
      final s = (t['status'] ?? 'Open').toString().toLowerCase();
      return s == filter.toLowerCase();
    }).length;
  }

  List<dynamic> _filterTickets(
    List<dynamic> tickets,
    String selectedFilter,
    String searchQuery,
    String sortBy,
  ) {
    var list = List<dynamic>.from(tickets);

    if (selectedFilter != 'All') {
      list = list.where((t) {
        final s = (t['status'] ?? 'Open').toString().toLowerCase();
        return s == selectedFilter.toLowerCase();
      }).toList();
    }

    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list.where((t) {
        final id = (t['id'] ?? '').toString().toLowerCase();
        final name = (t['customer_name'] ?? '').toString().toLowerCase();
        final phone = (t['customer_phone'] ?? '').toString().toLowerCase();
        final email = (t['customer_email'] ?? '').toString().toLowerCase();
        final subject = (t['subject'] ?? '').toString().toLowerCase();
        final msg = (t['message'] ?? '').toString().toLowerCase();
        final status = (t['status'] ?? '').toString().toLowerCase();

        return id.contains(q) ||
            name.contains(q) ||
            phone.contains(q) ||
            email.contains(q) ||
            subject.contains(q) ||
            msg.contains(q) ||
            status.contains(q);
      }).toList();
    }

    list.sort((a, b) {
      switch (sortBy) {
        case 'Oldest':
          final dateA = DateTime.tryParse(a['created_at']?.toString() ?? '') ?? DateTime(0);
          final dateB = DateTime.tryParse(b['created_at']?.toString() ?? '') ?? DateTime(0);
          return dateA.compareTo(dateB);
        case 'Status':
          int getRank(String s) {
            switch (s.toLowerCase()) {
              case 'open':
                return 0;
              case 'in progress':
                return 1;
              case 'resolved':
                return 2;
              case 'closed':
                return 3;
              default:
                return 4;
            }
          }
          final rankA = getRank(a['status']?.toString() ?? '');
          final rankB = getRank(b['status']?.toString() ?? '');
          if (rankA != rankB) return rankA.compareTo(rankB);
          final dateA = DateTime.tryParse(a['created_at']?.toString() ?? '') ?? DateTime(0);
          final dateB = DateTime.tryParse(b['created_at']?.toString() ?? '') ?? DateTime(0);
          return dateB.compareTo(dateA);
        case 'Name':
          final nameA = (a['customer_name'] ?? '').toString().toLowerCase();
          final nameB = (b['customer_name'] ?? '').toString().toLowerCase();
          return nameA.compareTo(nameB);
        case 'Latest':
        default:
          final dateA = DateTime.tryParse(a['created_at']?.toString() ?? '') ?? DateTime(0);
          final dateB = DateTime.tryParse(b['created_at']?.toString() ?? '') ?? DateTime(0);
          return dateB.compareTo(dateA);
      }
    });

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final tickets = ref.watch(adminTicketsListProvider);
    final isLoading = ref.watch(adminTicketsLoadingProvider);
    final isFetchingFresh = ref.watch(adminTicketsFetchingFreshProvider);
    final selectedFilter = ref.watch(adminTicketFilterProvider);
    final sortBy = ref.watch(adminTicketSortProvider);
    final searchQuery = ref.watch(adminTicketSearchQueryProvider);
    final filtered = _filterTickets(tickets, selectedFilter, searchQuery, sortBy);

    void clearSearch() {
      _searchCtrl.clear();
      ref.read(adminTicketSearchQueryProvider.notifier).state = '';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Text(
              'Customer Tickets',
              style: GoogleFonts.outfit(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${tickets.length}',
                style: GoogleFonts.outfit(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF15803D),
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          AdminTicketFilterBar(
            searchController: _searchCtrl,
            searchQuery: searchQuery,
            selectedFilter: selectedFilter,
            sortBy: sortBy,
            totalTicketsCount: tickets.length,
            countForFilter: (filter) => _getCountForFilter(tickets, filter),
            onSearchChanged: (val) =>
                ref.read(adminTicketSearchQueryProvider.notifier).state = val,
            onClearSearch: clearSearch,
            onTapSort: () => showAdminTicketSortSheet(
              context,
              currentSortBy: sortBy,
              onSelected: (value) => ref.read(adminTicketSortProvider.notifier).state = value,
            ),
            onSelectFilter: (filter) =>
                ref.read(adminTicketFilterProvider.notifier).state = filter,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
          if (isFetchingFresh)
            Container(
              height: 2.5,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF185B3A), Color(0xFF4ADE80), Color(0xFF185B3A)],
                ),
              ),
            ),
          Expanded(
            child: isLoading
                ? AdminTicketSkeletonList(shimmerAnimation: _shimmerAnim)
                : RefreshIndicator(
                    color: const Color(0xFF185B3A),
                    onRefresh: _fetchTickets,
                    child: filtered.isEmpty
                        ? AdminTicketEmptyState(
                            searchQuery: searchQuery,
                            selectedFilter: selectedFilter,
                            onClearSearch: clearSearch,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final ticket = filtered[index] as Map<String, dynamic>;
                              return AdminTicketCard(
                                ticket: ticket,
                                onUpdateStatus: _updateTicketStatus,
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
