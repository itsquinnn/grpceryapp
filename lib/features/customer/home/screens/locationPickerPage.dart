import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/features/customer/home/providers/homeProviders.dart';
import 'package:app/features/customer/home/widgets/locationPickerConfirmSheet.dart';
import 'package:app/features/customer/home/widgets/locationPickerMapControls.dart';
import 'package:app/features/customer/home/widgets/locationPickerSearchBar.dart';
import 'package:app/features/customer/profile/screens/addAddressDetailsPage.dart';

class LocationPickerPage extends ConsumerStatefulWidget {
  final bool isAddingNewAddress;
  const LocationPickerPage({super.key, this.isAddingNewAddress = false});

  @override
  ConsumerState<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends ConsumerState<LocationPickerPage> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  Timer? _searchDebounceTimer;

  LocationPickerState get _pickerState => ref.watch(locationPickerProvider);
  LatLng get _center => _pickerState.center;
  LatLng? get _userLocation => _pickerState.userLocation;
  bool get _isLoading => _pickerState.isLoading;
  String get _currentAddress => _pickerState.currentAddress;
  String get _mainAddress => _pickerState.mainAddress;
  String get _subAddress => _pickerState.subAddress;
  List<dynamic> get _suggestions => _pickerState.suggestions;
  bool get _isSearching => _pickerState.isSearching;
  String get _currentMapLayer => _pickerState.currentMapLayer;
  bool get _isTrackingUser => _pickerState.isTrackingUser;
  bool get _showLayerMenu => _pickerState.showLayerMenu;
  String get _mapProvider => _pickerState.mapProvider;
  bool get _showProviderMenu => _pickerState.showProviderMenu;

  void _updateState(LocationPickerState Function(LocationPickerState s) updater) {
    ref.read(locationPickerProvider.notifier).update(updater);
  }

  String _getMapUrl() {
    switch (_currentMapLayer) {
      case 'satellite':
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case 'topo':
        return 'https://a.tile.opentopomap.org/{z}/{x}/{y}.png';
      case 'esri_street':
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}';
      case 'standard':
      default:
        if (_mapProvider == 'hot') {
          return 'https://a.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png';
        } else if (_mapProvider == 'topo') {
          return 'https://a.tile.opentopomap.org/{z}/{x}/{y}.png';
        }
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchDebounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    _fetchAddress(_center);
    await _locateUserGPS(showError: false);
  }

  Future<void> _locateUserGPS({bool showError = true}) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled && showError && mounted) {
      _showToast('Location services might be disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (showError && mounted) _showToast('Location permissions are denied.');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (showError && mounted) _showToast('Location permissions are permanently denied.');
      return;
    }

    try {
      final position = await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.best,
            timeLimit: const Duration(seconds: 10),
          );

      if (mounted) {
        final loc = LatLng(position.latitude, position.longitude);
        _updateState((s) => s.copyWith(userLocation: loc, center: loc, isTrackingUser: true));
        _mapController.move(loc, 15.0);
        await _fetchAddress(loc);
      }
    } catch (e) {
      debugPrint('Error getting GPS location: $e');
      if (showError && mounted) _showToast('Could not fetch exact location.');
    }
  }

  Future<void> _fetchAddress(LatLng position) async {
    if (!mounted) return;
    _updateState((s) => s.copyWith(isLoading: true));
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}&zoom=18&addressdetails=1',
      );
      final response = await http.get(url, headers: {'User-Agent': 'com.dovan.groceryapp'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['display_name'] != null && mounted) {
          final String displayName = data['display_name'];
          String mainAddr = displayName.split(',').first.trim();
          String subAddr = displayName;

          if (data['address'] != null) {
            final address = data['address'];
            final String? primary = address['road'] ??
                address['suburb'] ??
                address['neighbourhood'] ??
                address['village'] ??
                address['town'] ??
                address['city'] ??
                address['county'] ??
                address['amenity'] ??
                address['building'];

            if (primary != null && primary.isNotEmpty) {
              mainAddr = primary;
            }

            final subParts = <String>[];
            for (final part in displayName.split(',')) {
              final trimmed = part.trim();
              if (trimmed != mainAddr && !subParts.contains(trimmed)) {
                subParts.add(trimmed);
              }
            }
            subAddr = subParts.take(3).join(', ');
            if (subAddr.isEmpty) subAddr = displayName;
          }

          _updateState(
            (s) => s.copyWith(currentAddress: displayName, mainAddress: mainAddr, subAddress: subAddr),
          );
        }
      }
    } catch (e) {
      debugPrint('Error fetching address: $e');
      if (mounted) {
        _updateState((s) => s.copyWith(subAddress: 'Could not fetch address details.'));
      }
    }
    if (mounted) _updateState((s) => s.copyWith(isLoading: false));
  }

  void _onSearchChanged(String query) {
    if (query.trim().isEmpty) {
      _updateState((s) => s.copyWith(suggestions: []));
      return;
    }
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      _fetchSuggestions(query);
    });
  }

  Future<void> _fetchSuggestions(String query) async {
    _updateState((s) => s.copyWith(isSearching: true));
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&addressdetails=1&limit=5&countrycodes=np',
      );
      final response = await http.get(url, headers: {'User-Agent': 'com.dovan.groceryapp'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        if (mounted) _updateState((s) => s.copyWith(suggestions: data));
      }
    } catch (e) {
      debugPrint('Suggestions fetch error: $e');
    }
    if (mounted) _updateState((s) => s.copyWith(isSearching: false));
  }

  void _selectSuggestion(dynamic suggestion) {
    _searchFocusNode.unfocus();
    final lat = double.parse(suggestion['lat'].toString());
    final lon = double.parse(suggestion['lon'].toString());
    final newCenter = LatLng(lat, lon);

    _searchController.text = suggestion['display_name'];
    _updateState((s) => s.copyWith(suggestions: [], center: newCenter, isTrackingUser: false));

    _mapController.move(newCenter, 15.0);
    _fetchAddress(newCenter);
  }

  Future<void> _searchPlace(String query) async {
    if (query.trim().isEmpty) return;
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=1&countrycodes=np',
      );
      final response = await http.get(url, headers: {'User-Agent': 'com.dovan.groceryapp'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        if (data.isNotEmpty) {
          final lat = double.parse(data[0]['lat'].toString());
          final lon = double.parse(data[0]['lon'].toString());
          final newCenter = LatLng(lat, lon);
          if (mounted) {
            _updateState((s) => s.copyWith(center: newCenter, isTrackingUser: false));
            _mapController.move(newCenter, 15.0);
            _fetchAddress(newCenter);
          }
        } else if (mounted) {
          _showToast('No places found for that search.');
        }
      }
    } catch (e) {
      debugPrint('Search error: $e');
      if (mounted) _showToast('Error searching for place.');
    }
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _saveLocation() async {
    if (_mainAddress == 'Please select delivery location' ||
        _currentAddress == 'Move map to select location') {
      if (mounted) _showToast('Please move the map to select a valid location.');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final finalAddress = '$_mainAddress, $_subAddress';
    await prefs.setString('user_location', finalAddress);

    if (mounted) {
      if (widget.isAddingNewAddress) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddAddressDetailsPage(
              locationDetails: finalAddress,
              latitude: _center.latitude,
              longitude: _center.longitude,
            ),
          ),
        );
        if (result != null && mounted) Navigator.pop(context, result);
      } else {
        Navigator.pop(context, finalAddress);
      }
    }
  }

  void _zoomIn() {
    _mapController.move(_center, _mapController.camera.zoom + 1);
  }

  void _zoomOut() {
    _mapController.move(_center, _mapController.camera.zoom - 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 13.0,
              onPositionChanged: (position, hasGesture) {
                if (hasGesture) {
                  if (_isTrackingUser) {
                    _updateState((s) => s.copyWith(isTrackingUser: false));
                  }
                  if (position.center != null) {
                    _updateState((s) => s.copyWith(center: position.center!));
                  }
                }
              },
              onMapEvent: (event) {
                if (event is MapEventMoveEnd) {
                  _debounceTimer?.cancel();
                  _debounceTimer = Timer(const Duration(milliseconds: 600), () {
                    _fetchAddress(_center);
                  });
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _getMapUrl(),
                userAgentPackageName: 'com.dovan.groceryapp',
              ),
              if (_userLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _userLocation!,
                      width: 48,
                      height: 48,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E523A).withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: Color(0xFF1E523A),
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.white, spreadRadius: 2.5)],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LocationPickerSearchBar(
              controller: _searchController,
              focusNode: _searchFocusNode,
              isSearching: _isSearching,
              suggestions: _suggestions,
              onChanged: _onSearchChanged,
              onSubmitted: _searchPlace,
              onSelectSuggestion: _selectSuggestion,
              onBack: () => Navigator.pop(context),
            ),
          ),
          Center(
            child: LocationPickerCenterPin(
              isLoading: _isLoading,
              mainAddress: _mainAddress,
            ),
          ),
          Positioned(
            bottom: 220,
            right: 15,
            child: LocationPickerMapControls(
              currentMapLayer: _currentMapLayer,
              mapProvider: _mapProvider,
              showLayerMenu: _showLayerMenu,
              showProviderMenu: _showProviderMenu,
              isTrackingUser: _isTrackingUser,
              onToggleProviderMenu: () {
                _updateState((s) => s.copyWith(
                  showProviderMenu: !_showProviderMenu,
                  showLayerMenu: !_showProviderMenu ? false : s.showLayerMenu,
                ));
              },
              onToggleLayerMenu: () {
                _updateState((s) => s.copyWith(
                  showLayerMenu: !_showLayerMenu,
                  showProviderMenu: !_showLayerMenu ? false : s.showProviderMenu,
                ));
              },
              onSelectProvider: (providerId) {
                _updateState((s) => s.copyWith(
                  mapProvider: providerId,
                  currentMapLayer: 'standard',
                  showProviderMenu: false,
                ));
              },
              onSelectLayer: (layerId) {
                _updateState((s) => s.copyWith(
                  currentMapLayer: layerId,
                  showLayerMenu: false,
                ));
              },
              onLocateUser: () => _locateUserGPS(showError: true),
              onZoomIn: _zoomIn,
              onZoomOut: _zoomOut,
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: LocationPickerConfirmSheet(
              mainAddress: _mainAddress,
              subAddress: _subAddress,
              isLoading: _isLoading,
              onEdit: () => _searchFocusNode.requestFocus(),
              onConfirm: _saveLocation,
            ),
          ),
        ],
      ),
    );
  }
}
