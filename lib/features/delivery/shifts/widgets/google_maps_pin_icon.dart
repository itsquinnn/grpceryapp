import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const String _googleMapsPinSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
  <path fill="#EA4335" d="M12 2C8.13 2 5 5.13 5 9c0 1.74.63 3.34 1.67 4.58L12 22l5.33-8.42A6.96 6.96 0 0 0 19 9c0-3.87-3.13-7-7-7z"/>
  <path fill="#4285F4" d="M12 2c3.87 0 7 3.13 7 7 0 1.74-.63 3.34-1.67 4.58L12 22V2z"/>
  <path fill="#FBBC04" d="M5.62 11.96A6.97 6.97 0 0 1 5 9c0-1.93.78-3.68 2.05-4.95L12 9l-6.38 2.96z"/>
  <path fill="#34A853" d="M12 14.5 6.67 13.58 12 22l5.33-8.42z"/>
  <circle cx="12" cy="9" r="3" fill="#FFFFFF"/>
</svg>
''';

/// Reusable Google Maps pin vector icon for rider order cards and details.
class GoogleMapsPinIcon extends StatelessWidget {
  final double size;

  const GoogleMapsPinIcon({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      _googleMapsPinSvg,
      width: size,
      height: size,
    );
  }
}
