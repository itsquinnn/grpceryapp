import 'package:flutter/material.dart';

class SavedAddressesSkeletonList extends StatefulWidget {
  const SavedAddressesSkeletonList({super.key});

  @override
  State<SavedAddressesSkeletonList> createState() => _SavedAddressesSkeletonListState();
}

class _SavedAddressesSkeletonListState extends State<SavedAddressesSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _colorAnimation = ColorTween(
      begin: const Color(0xFFEBECEF),
      end: const Color(0xFFD9DBE0),
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: 3,
      itemBuilder: (context, index) {
        return AnimatedBuilder(
          animation: _colorAnimation,
          builder: (context, _) {
            final color = _colorAnimation.value ?? const Color(0xFFEBECEF);
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF0F1F3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          _SkeletonBox(width: 24, height: 24, radius: 6, color: color),
                          const SizedBox(width: 10),
                          _SkeletonBox(width: 80, height: 16, radius: 4, color: color),
                          const SizedBox(width: 8),
                          _SkeletonBox(width: 50, height: 16, radius: 4, color: color),
                        ],
                      ),
                      Row(
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 14),
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: Colors.grey.shade200),
                  const SizedBox(height: 14),
                  _SkeletonBox(width: 140, height: 14, radius: 4, color: color),
                  const SizedBox(height: 8),
                  _SkeletonBox(width: 100, height: 12, radius: 4, color: color),
                  const SizedBox(height: 8),
                  _SkeletonBox(width: double.infinity, height: 12, radius: 4, color: color),
                  const SizedBox(height: 4),
                  _SkeletonBox(width: 200, height: 12, radius: 4, color: color),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final Color color;

  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.radius,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
