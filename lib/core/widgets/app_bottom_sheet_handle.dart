import 'package:flutter/material.dart';

/// Standard rounded drag handle shown at the top of modal bottom sheets.
class AppBottomSheetHandle extends StatelessWidget {
  final EdgeInsetsGeometry margin;

  const AppBottomSheetHandle({
    super.key,
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: margin,
        decoration: BoxDecoration(
          color: const Color(0xFFCBD5E1),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
