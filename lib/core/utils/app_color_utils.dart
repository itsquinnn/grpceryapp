import 'package:flutter/material.dart';
import 'package:app/core/theme/app_colors.dart';

/// Parses a hex string like `#185B3A` or `185B3A` into a [Color].
Color parseHexColor(String? hex, {Color fallback = AppColors.primary}) {
  if (hex == null) return fallback;
  var clean = hex.replaceAll('#', '').trim();
  if (clean.isEmpty || clean.toLowerCase() == 'null') return fallback;
  if (clean.length == 6) clean = 'FF$clean';
  final parsed = int.tryParse(clean, radix: 16);
  return parsed != null ? Color(parsed) : fallback;
}

/// Converts a [Color] into an uppercase `#RRGGBB` string.
String colorToHex(Color color) {
  return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2, 8).toUpperCase()}';
}
