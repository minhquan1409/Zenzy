import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_colors.dart';

class PickedLocation {
  final LatLng coords;
  final String? placeName;
  final String? fullAddress;

  const PickedLocation({
    required this.coords,
    this.placeName,
    this.fullAddress,
  });
}

class MapLocationPicker extends StatefulWidget {
  final LatLng initialCenter;
  final LatLng? myLocation;
  final String title;

  const MapLocationPicker({
    super.key,
    required this.initialCenter,
    this.myLocation,
    this.title = 'Choose location',
  });

  static Future<PickedLocation?> show(
    BuildContext context, {
    required LatLng initialCenter,
    LatLng? myLocation,
    String title = 'Choose location',
  }) {
    return Navigator.of(context, rootNavigator: true).push<PickedLocation>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => MapLocationPicker(
          initialCenter: initialCenter,
          myLocation: myLocation,
          title: title,
        ),
      ),
    );
  }

  @override
  State<MapLocationPicker> createState() => _MapLocationPickerState();
}

class _MapLocationPickerState extends State<MapLocationPicker> {
  final MapController _mapController = MapController();
  late LatLng _picked;
  double _currentZoom = 16.5;

  Timer? _debounce;
  int _lookupSeq = 0;
  bool _isResolving = false;
  String? _placeName;
  String? _fullAddress;

  @override
  void initState() {
    super.initState();
    _picked = widget.initialCenter;
    _resolvePlace(_picked);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _scheduleResolve(LatLng target, {bool immediate = false}) {
    _debounce?.cancel();
    if (immediate) {
      _resolvePlace(target);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _resolvePlace(target);
    });
  }

  void _moveTo(LatLng target) {
    setState(() => _picked = target);
    _mapController.move(target, _currentZoom);
    _scheduleResolve(target, immediate: true);
  }

  bool _looksLikePlusCode(String value) {
    return RegExp(r'^[A-Z0-9]{4,8}\+[A-Z0-9]{2,4}$').hasMatch(value.trim());
  }

  Future<void> _resolvePlace(LatLng target) async {
    final seq = ++_lookupSeq;
    if (mounted) setState(() => _isResolving = true);

    String? shortName;
    String? addressLine;

    // 1. Ưu tiên Geocoding native của iOS/Android
    try {
      final geocoding = Geocoding();
      final placemarks = await geocoding.placemarkFromCoordinates(
        target.latitude,
        target.longitude,
      );

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final rawName = (p.name ?? '').trim();
        final street = (p.street ?? '').trim();
        final ward = (p.subLocality ?? '').trim();
        final district = (p.subAdministrativeArea ?? '').trim();
        final city = (p.administrativeArea ?? '').trim();

        final primary = (rawName.isNotEmpty && !_looksLikePlusCode(rawName))
            ? rawName
            : street;

        final shortParts = <String>[
          if (primary.isNotEmpty) primary,
          if (ward.isNotEmpty &&
              !primary.toLowerCase().contains(ward.toLowerCase()))
            ward,
        ];
        if (shortParts.isNotEmpty) {
          shortName = shortParts.join(', ');
        }

        final fullParts = <String>[
          if (street.isNotEmpty) street,
          if (ward.isNotEmpty &&
              !street.toLowerCase().contains(ward.toLowerCase()))
            ward,
          if (district.isNotEmpty) district,
          if (city.isNotEmpty && city.toLowerCase() != district.toLowerCase())
            city,
        ];
        if (fullParts.isNotEmpty) {
          addressLine = fullParts.join(', ');
        }
      }
    } catch (_) {}

    // 2. Dự phòng qua OpenStreetMap Nominatim nếu thiết bị không trả về tên đường
    if (shortName == null || shortName.isEmpty) {
      try {
        final res = await Dio().get(
          'https://nominatim.openstreetmap.org/reverse',
          queryParameters: {
            'format': 'jsonv2',
            'lat': target.latitude,
            'lon': target.longitude,
            'accept-language': 'vi',
          },
          options: Options(
            headers: {'User-Agent': 'com.zenzy.app'},
            receiveTimeout: const Duration(seconds: 5),
          ),
        );

        final data = res.data;
        final addr = data?['address'] as Map<String, dynamic>?;
        if (addr != null) {
          final poi = (data?['name'] ?? '').toString().trim();
          final houseNo = (addr['house_number'] ?? '').toString().trim();
          final road = (addr['road'] ?? '').toString().trim();
          final ward =
              (addr['suburb'] ?? addr['quarter'] ?? '').toString().trim();
          final district =
              (addr['city_district'] ?? addr['district'] ?? '')
                  .toString()
                  .trim();
          final city =
              (addr['city'] ?? addr['state'] ?? '').toString().trim();

          final streetPart = [houseNo, road]
              .where((s) => s.isNotEmpty)
              .join(' ')
              .trim();
          final primary = poi.isNotEmpty ? poi : streetPart;

          final shortParts = <String>[
            if (primary.isNotEmpty) primary,
            if (ward.isNotEmpty &&
                !primary.toLowerCase().contains(ward.toLowerCase()))
              ward,
          ];
          if (shortParts.isNotEmpty) {
            shortName = shortParts.join(', ');
          }

          final fullParts = <String>[
            if (streetPart.isNotEmpty) streetPart,
            if (ward.isNotEmpty) ward,
            if (district.isNotEmpty) district,
            if (city.isNotEmpty && city.toLowerCase() != district.toLowerCase())
              city,
          ];
          if (fullParts.isNotEmpty) {
            addressLine = fullParts.join(', ');
          }
        }
      } catch (_) {}
    }

    if (!mounted || seq != _lookupSeq) return;
    setState(() {
      _placeName = shortName;
      _fullAddress = addressLine ?? shortName;
      _isResolving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 4,
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: widget.initialCenter,
                initialZoom: _currentZoom,
                onTap: (_, point) => _moveTo(point),
                onPositionChanged: (camera, hasGesture) {
                  _currentZoom = camera.zoom;
                  if (hasGesture) {
                    setState(() => _picked = camera.center);
                    _scheduleResolve(camera.center);
                  }
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'com.zenzy.app',
                ),
                if (widget.myLocation != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: widget.myLocation!,
                        width: 22,
                        height: 22,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // Ghim cố định ở tâm bản đồ
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 36),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    Container(
                      width: 3,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Thanh hướng dẫn nổi phía trên
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Text(
                  'Drag the map or tap anywhere to place the pin',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),

          // Bảng xác nhận địa điểm & nút định vị lại phía dưới
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.myLocation != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => _moveTo(widget.myLocation!),
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.my_location_rounded,
                              size: 21,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.pin_drop_rounded,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isResolving
                                          ? 'Finding street name...'
                                          : (_placeName ?? 'Pinned location'),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${_picked.latitude.toStringAsFixed(5)}, ${_picked.longitude.toStringAsFixed(5)}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(
                                PickedLocation(
                                  coords: _picked,
                                  placeName: _placeName,
                                  fullAddress: _fullAddress,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Confirm Location',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}