import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/utils/app_color_utils.dart';
import 'package:app/core/widgets/skeletonImage.dart';

class AdminHomeDealCard extends StatelessWidget {
  final Map<String, dynamic> deal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AdminHomeDealCard({
    super.key,
    required this.deal,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final title = (deal['title'] ?? 'Deal').toString();
    final subtitle = (deal['subtitle'] ?? '').toString();
    final badge = (deal['badge_text'] ?? 'SALE').toString();
    final image = (deal['image_url'] ?? '').toString();
    final boundCount = (deal['product_ids'] is List) ? (deal['product_ids'] as List).length : 0;
    final bgColor = parseHexColor(
      deal['bg_color']?.toString(),
      fallback: const Color(0xFFE8F5EE),
    );
    final btnColor = parseHexColor(
      deal['button_color']?.toString(),
      fallback: const Color(0xFF185B3A),
    );
    final discount = deal['discount_percent']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Banner Card Preview
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 11,
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: btnColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                badge,
                                style: GoogleFonts.outfit(
                                  color: btnColor,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (discount.isNotEmpty && discount != '0') ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '$discount% OFF',
                                  style: GoogleFonts.outfit(
                                    color: const Color(0xFFDC2626),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          title,
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              color: const Color(0xFF64748B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ),
                if (image.isNotEmpty)
                  Expanded(
                    flex: 9,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(18),
                      ),
                      child: SkeletonImage(imageUrl: image, fit: BoxFit.cover, height: 110),
                    ),
                  ),
              ],
            ),
          ),

          // Footer Actions & Product count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: boundCount > 0 ? const Color(0xFFDCFCE7) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: boundCount > 0 ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.link_rounded,
                        size: 14,
                        color: boundCount > 0 ? const Color(0xFF15803D) : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$boundCount Products Bound',
                        style: GoogleFonts.outfit(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: boundCount > 0 ? const Color(0xFF15803D) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Edit Banner',
                      icon: const Icon(Icons.edit_outlined, size: 19, color: Color(0xFF475569)),
                      onPressed: onEdit,
                    ),
                    IconButton(
                      tooltip: 'Delete Banner',
                      icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFE11D48)),
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
