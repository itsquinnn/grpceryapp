import 'package:flutter/material.dart';

class LocationPickerMapControls extends StatelessWidget {
  final String currentMapLayer;
  final String mapProvider;
  final bool showLayerMenu;
  final bool showProviderMenu;
  final bool isTrackingUser;
  final VoidCallback onToggleProviderMenu;
  final VoidCallback onToggleLayerMenu;
  final ValueChanged<String> onSelectProvider;
  final ValueChanged<String> onSelectLayer;
  final VoidCallback onLocateUser;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const LocationPickerMapControls({
    super.key,
    required this.currentMapLayer,
    required this.mapProvider,
    required this.showLayerMenu,
    required this.showProviderMenu,
    required this.isTrackingUser,
    required this.onToggleProviderMenu,
    required this.onToggleLayerMenu,
    required this.onSelectProvider,
    required this.onSelectLayer,
    required this.onLocateUser,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  Widget _buildOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        color: Colors.transparent,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? const Color(0xFF1E523A) : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildSquareButton({required Widget child, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 5)],
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final divider = Container(width: 1, height: 16, color: Colors.grey.withValues(alpha: 0.3));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (showProviderMenu)
              Container(
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 5)],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildOption(
                      label: '1',
                      isSelected: mapProvider == 'cartodb' && currentMapLayer == 'standard',
                      onTap: () => onSelectProvider('cartodb'),
                    ),
                    divider,
                    _buildOption(
                      label: '2',
                      isSelected: mapProvider == 'osm' && currentMapLayer == 'standard',
                      onTap: () => onSelectProvider('osm'),
                    ),
                    divider,
                    _buildOption(
                      label: '3',
                      isSelected: mapProvider == 'light' && currentMapLayer == 'standard',
                      onTap: () => onSelectProvider('light'),
                    ),
                    divider,
                    _buildOption(
                      label: '4',
                      isSelected: mapProvider == 'hot' && currentMapLayer == 'standard',
                      onTap: () => onSelectProvider('hot'),
                    ),
                  ],
                ),
              ),
            _buildSquareButton(
              onTap: onToggleProviderMenu,
              child: Icon(
                Icons.public,
                color: showProviderMenu ? const Color(0xFF1E523A) : Colors.black87,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (showLayerMenu)
              Container(
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 5)],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildOption(
                      label: '1',
                      isSelected: currentMapLayer == 'standard',
                      onTap: () => onSelectLayer('standard'),
                    ),
                    divider,
                    _buildOption(
                      label: '2',
                      isSelected: currentMapLayer == 'satellite',
                      onTap: () => onSelectLayer('satellite'),
                    ),
                    divider,
                    _buildOption(
                      label: '3',
                      isSelected: currentMapLayer == 'topo',
                      onTap: () => onSelectLayer('topo'),
                    ),
                    divider,
                    _buildOption(
                      label: '4',
                      isSelected: currentMapLayer == 'esri_street',
                      onTap: () => onSelectLayer('esri_street'),
                    ),
                  ],
                ),
              ),
            _buildSquareButton(
              onTap: onToggleLayerMenu,
              child: Icon(
                Icons.layers,
                color: showLayerMenu ? const Color(0xFF1E523A) : Colors.black87,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildSquareButton(
          onTap: onLocateUser,
          child: Icon(
            Icons.my_location,
            color: isTrackingUser ? Colors.blue : Colors.black87,
            size: 20,
          ),
        ),
        const SizedBox(height: 20),
        Column(
          children: [
            GestureDetector(
              onTap: onZoomIn,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 5)],
                ),
                child: const Icon(Icons.add, color: Colors.black87),
              ),
            ),
            Container(height: 1, width: 40, color: Colors.grey.withValues(alpha: 0.2)),
            GestureDetector(
              onTap: onZoomOut,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 5)],
                ),
                child: const Icon(Icons.remove, color: Colors.black87),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
