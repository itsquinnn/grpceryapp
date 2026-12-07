import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminTicketSkeletonList extends StatelessWidget {
  final Animation<double> shimmerAnimation;

  const AdminTicketSkeletonList({
    super.key,
    required this.shimmerAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: shimmerAnimation,
      builder: (context, _) {
        final opacity = shimmerAnimation.value;
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 6,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _buildSkeletonCard(opacity),
        );
      },
    );
  }

  Widget _buildSkeletonCard(double opacity) {
    Widget shimmerBox(double w, double h, {double radius = 8}) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0).withValues(alpha: opacity),
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  shimmerBox(28, 28, radius: 8),
                  const SizedBox(width: 8),
                  shimmerBox(80, 12),
                  const SizedBox(width: 8),
                  shimmerBox(90, 20, radius: 6),
                ],
              ),
              shimmerBox(64, 22, radius: 12),
            ],
          ),
          const SizedBox(height: 14),
          shimmerBox(double.infinity, 13),
          const SizedBox(height: 8),
          shimmerBox(double.infinity, 52, radius: 10),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              shimmerBox(140, 11),
              shimmerBox(96, 11),
            ],
          ),
        ],
      ),
    );
  }
}

class AdminTicketEmptyState extends StatelessWidget {
  final String searchQuery;
  final String selectedFilter;
  final VoidCallback onClearSearch;

  const AdminTicketEmptyState({
    super.key,
    required this.searchQuery,
    required this.selectedFilter,
    required this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.18),
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: searchQuery.isNotEmpty
                      ? const Color(0xFFFEF2F2)
                      : const Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  searchQuery.isNotEmpty
                      ? Icons.search_off_rounded
                      : Icons.support_agent_rounded,
                  size: 36,
                  color: searchQuery.isNotEmpty
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF16A34A),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                searchQuery.isNotEmpty
                    ? 'No Tickets Found'
                    : 'No ${selectedFilter == 'All' ? '' : selectedFilter} Tickets',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  searchQuery.isNotEmpty
                      ? 'No tickets match "$searchQuery". Try different keywords or clear the search.'
                      : 'Customer requests and inquiries will show up here.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 12.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
              if (searchQuery.isNotEmpty) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: onClearSearch,
                  icon: const Icon(Icons.clear_rounded, size: 16, color: Color(0xFF185B3A)),
                  label: Text(
                    'Clear Search',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF185B3A),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
