import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';
import 'package:app/core/widgets/app_search_bar.dart';

class AdminTicketFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final String searchQuery;
  final String selectedFilter;
  final String sortBy;
  final int totalTicketsCount;
  final int Function(String filter) countForFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onTapSort;
  final ValueChanged<String> onSelectFilter;

  const AdminTicketFilterBar({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.selectedFilter,
    required this.sortBy,
    required this.totalTicketsCount,
    required this.countForFilter,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onTapSort,
    required this.onSelectFilter,
  });

  static const List<String> _filters = ['All', 'Open', 'In Progress', 'Resolved', 'Closed'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      child: Column(
        children: [
          AppSearchBar(
            controller: searchController,
            hintText: 'Search tickets, customer, phone...',
            query: searchQuery,
            onChanged: onSearchChanged,
            onClear: onClearSearch,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                // Sort chip
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: onTapSort,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: sortBy != 'Latest'
                            ? const Color(0xFF185B3A)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: sortBy != 'Latest'
                              ? const Color(0xFF185B3A)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sort_rounded,
                            size: 13,
                            color: sortBy != 'Latest' ? Colors.white : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            sortBy == 'Latest' ? 'Sort' : sortBy,
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: sortBy != 'Latest' ? FontWeight.w700 : FontWeight.w600,
                              color: sortBy != 'Latest' ? Colors.white : const Color(0xFF475569),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 14,
                            color: sortBy != 'Latest' ? Colors.white : const Color(0xFF94A3B8),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Vertical divider between sort & status chips
                Container(
                  width: 1,
                  height: 24,
                  margin: const EdgeInsets.only(right: 8, top: 4),
                  color: const Color(0xFFE2E8F0),
                ),
                // Status filter chips
                ..._filters.map((filter) {
                  final isSelected = selectedFilter == filter;
                  final count = countForFilter(filter);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onSelectFilter(filter);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF185B3A) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF185B3A) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            filter == 'All' && totalTicketsCount > 0
                                ? 'All ($totalTicketsCount)'
                                : (count > 0 ? '$filter ($count)' : filter),
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                              color: isSelected ? Colors.white : const Color(0xFF475569),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void showAdminTicketSortSheet(
  BuildContext context, {
  required String currentSortBy,
  required ValueChanged<String> onSelected,
}) {
  HapticFeedback.lightImpact();
  const sortOptions = [
    ('Latest', 'Latest First', Icons.schedule_rounded),
    ('Oldest', 'Oldest First', Icons.history_rounded),
    ('Status', 'Pending First', Icons.priority_high_rounded),
    ('Name', 'Customer (A-Z)', Icons.sort_by_alpha_rounded),
  ];

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppBottomSheetHandle(),
          const SizedBox(height: 16),
          Text(
            'Sort by',
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: sortOptions.map((opt) {
              final isSelected = currentSortBy == opt.$1;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onSelected(opt.$1);
                  Navigator.pop(ctx);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF185B3A) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF185B3A) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        opt.$3,
                        size: 14,
                        color: isSelected ? Colors.white : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        opt.$2,
                        style: GoogleFonts.outfit(
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected ? Colors.white : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ),
  );
}
