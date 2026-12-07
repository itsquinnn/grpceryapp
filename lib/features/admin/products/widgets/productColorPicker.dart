import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/utils/app_color_utils.dart' as color_utils;

/// Self-contained RGB color picker dialog widget.
class RgbColorPickerDialog extends StatefulWidget {
  final String? initialHex;
  final ValueChanged<String?> onSelected;

  const RgbColorPickerDialog({
    super.key,
    required this.initialHex,
    required this.onSelected,
  });

  static Color parseHexColor(String hex) {
    var cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 3) {
      cleaned = cleaned.split('').map((c) => '$c$c').join();
    }
    return color_utils.parseHexColor(cleaned, fallback: AppColors.primary);
  }

  static int colorR(Color c) => (c.r * 255.0).round().clamp(0, 255);
  static int colorG(Color c) => (c.g * 255.0).round().clamp(0, 255);
  static int colorB(Color c) => (c.b * 255.0).round().clamp(0, 255);

  static String rgbToHex(int r, int g, int b) =>
      color_utils.colorToHex(Color.fromARGB(255, r.clamp(0, 255), g.clamp(0, 255), b.clamp(0, 255)));

  @override
  State<RgbColorPickerDialog> createState() => _RgbColorPickerDialogState();
}

class _RgbColorPickerDialogState extends State<RgbColorPickerDialog> {
  static const _presets = [
    '#185B3A',
    '#10B981',
    '#3B82F6',
    '#F59E0B',
    '#EF4444',
    '#8B5CF6',
    '#06B6D4',
    '#1E293B',
  ];

  late Color _currentColor;
  late int _r;
  late int _g;
  late int _b;
  late final TextEditingController _hexTextCtrl;

  @override
  void initState() {
    super.initState();
    _currentColor = widget.initialHex != null
        ? RgbColorPickerDialog.parseHexColor(widget.initialHex!)
        : AppColors.primary;
    _r = RgbColorPickerDialog.colorR(_currentColor);
    _g = RgbColorPickerDialog.colorG(_currentColor);
    _b = RgbColorPickerDialog.colorB(_currentColor);
    _hexTextCtrl = TextEditingController(text: RgbColorPickerDialog.rgbToHex(_r, _g, _b));
  }

  @override
  void dispose() {
    _hexTextCtrl.dispose();
    super.dispose();
  }

  void _updateFromRgb({int? r, int? g, int? b}) {
    setState(() {
      if (r != null) _r = r.clamp(0, 255);
      if (g != null) _g = g.clamp(0, 255);
      if (b != null) _b = b.clamp(0, 255);
      _currentColor = Color.fromARGB(255, _r, _g, _b);
      _hexTextCtrl.text = RgbColorPickerDialog.rgbToHex(_r, _g, _b);
    });
  }

  Widget _buildRgbSlider({
    required String label,
    required Color labelColor,
    required int value,
    required LinearGradient gradient,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      children: [
        Container(
          width: 22,
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: labelColor,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 44,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: Text(
            value.toString(),
            style: GoogleFonts.outfit(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: 30,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: gradient,
                    border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
                  ),
                ),
                SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 12,
                    activeTrackColor: Colors.transparent,
                    inactiveTrackColor: Colors.transparent,
                    thumbColor: Colors.white,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 8,
                      elevation: 3,
                    ),
                    overlayColor: labelColor.withValues(alpha: 0.12),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                  ),
                  child: Slider(
                    value: value.toDouble().clamp(0.0, 255.0),
                    min: 0,
                    max: 255,
                    onChanged: (v) => onChanged(v.round()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hexString = RgbColorPickerDialog.rgbToHex(_r, _g, _b);

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Container(
        width: 360,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.palette_rounded, size: 18, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'RGB Color Picker',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(context),
                    splashRadius: 20,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 68,
                    height: 74,
                    decoration: BoxDecoration(
                      color: _currentColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.black.withValues(alpha: 0.1), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: _currentColor.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'rgb($_r, $_g, $_b)',
                                  style: GoogleFonts.outfit(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: 'rgb($_r, $_g, $_b)'));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Copied rgb($_r, $_g, $_b) to clipboard!'),
                                      duration: const Duration(seconds: 1),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                child: const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: Icon(Icons.copy_rounded, size: 14, color: Color(0xFF64748B)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _hexTextCtrl,
                                  style: GoogleFonts.outfit(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E293B),
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  onChanged: (val) {
                                    final clean = val.replaceAll('#', '').trim();
                                    if (clean.length == 6 || clean.length == 3) {
                                      final parsed = RgbColorPickerDialog.parseHexColor(val);
                                      setState(() {
                                        _r = RgbColorPickerDialog.colorR(parsed);
                                        _g = RgbColorPickerDialog.colorG(parsed);
                                        _b = RgbColorPickerDialog.colorB(parsed);
                                        _currentColor = parsed;
                                      });
                                    }
                                  },
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: hexString));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Copied $hexString to clipboard!'),
                                      duration: const Duration(seconds: 1),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                child: const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: Icon(Icons.copy_rounded, size: 14, color: Color(0xFF64748B)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildRgbSlider(
                      label: 'R',
                      labelColor: const Color(0xFFEF4444),
                      value: _r,
                      gradient: LinearGradient(
                        colors: [
                          Color.fromARGB(255, 0, _g, _b),
                          Color.fromARGB(255, 255, _g, _b),
                        ],
                      ),
                      onChanged: (val) => _updateFromRgb(r: val),
                    ),
                    const SizedBox(height: 8),
                    _buildRgbSlider(
                      label: 'G',
                      labelColor: const Color(0xFF10B981),
                      value: _g,
                      gradient: LinearGradient(
                        colors: [
                          Color.fromARGB(255, _r, 0, _b),
                          Color.fromARGB(255, _r, 255, _b),
                        ],
                      ),
                      onChanged: (val) => _updateFromRgb(g: val),
                    ),
                    const SizedBox(height: 8),
                    _buildRgbSlider(
                      label: 'B',
                      labelColor: const Color(0xFF3B82F6),
                      value: _b,
                      gradient: LinearGradient(
                        colors: [
                          Color.fromARGB(255, _r, _g, 0),
                          Color.fromARGB(255, _r, _g, 255),
                        ],
                      ),
                      onChanged: (val) => _updateFromRgb(b: val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFF0000),
                      Color(0xFFFF00FF),
                      Color(0xFF0000FF),
                      Color(0xFF00FFFF),
                      Color(0xFF00FF00),
                      Color(0xFFFFFF00),
                      Color(0xFFFF0000),
                    ],
                    stops: [0.0, 0.17, 0.33, 0.5, 0.67, 0.83, 1.0],
                  ),
                  border: Border.all(color: Colors.black.withValues(alpha: 0.1)),
                ),
                child: Center(
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: _currentColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Presets',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: _presets.map((hex) {
                      final c = RgbColorPickerDialog.parseHexColor(hex);
                      final isCur = hexString.toUpperCase() == hex.toUpperCase();
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _currentColor = c;
                            _r = RgbColorPickerDialog.colorR(c);
                            _g = RgbColorPickerDialog.colorG(c);
                            _b = RgbColorPickerDialog.colorB(c);
                            _hexTextCtrl.text = hex;
                          });
                        },
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isCur ? Colors.black87 : Colors.white,
                              width: isCur ? 2 : 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 2),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    onPressed: () {
                      widget.onSelected(null);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.block_rounded, size: 16, color: Color(0xFFEF4444)),
                    label: Text(
                      'No Color',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      elevation: 2,
                    ),
                    onPressed: () {
                      widget.onSelected(hexString);
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Apply Color',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _currentColor.computeLuminance() > 0.5 ? Colors.black87 : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
