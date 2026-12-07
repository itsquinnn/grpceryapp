import 'package:flutter/material.dart';

class AdminOrdersSkeletonList extends StatelessWidget {
  final Animation<Color?> skeletonAnimation;

  const AdminOrdersSkeletonList({
    super.key,
    required this.skeletonAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: skeletonAnimation,
      builder: (context, _) {
        final shimmer = skeletonAnimation.value ?? const Color(0xFFF1F5F9);
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 40),
          itemCount: 4,
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(color: shimmer, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 100,
                            height: 16,
                            decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(4)),
                          ),
                        ],
                      ),
                      Container(
                        width: 70,
                        height: 22,
                        decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(6)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: shimmer, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 120,
                            height: 13,
                            decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(4)),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            width: 80,
                            height: 11,
                            decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(4)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(width: 16, height: 16, decoration: BoxDecoration(color: shimmer, shape: BoxShape.circle)),
                            const SizedBox(width: 8),
                            Container(width: 130, height: 11, decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(3))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(width: 16, height: 16, decoration: BoxDecoration(color: shimmer, shape: BoxShape.circle)),
                            const SizedBox(width: 8),
                            Container(width: 150, height: 11, decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(3))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 90,
                        height: 18,
                        decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(4)),
                      ),
                      Container(
                        width: 95,
                        height: 28,
                        decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(8)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
