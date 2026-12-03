// import 'package:flutter/material.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:go_router/go_router.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:provider/provider.dart';
// import '../../../core/router/route_names.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/utils/geo_utils.dart';
// import '../../events/model/event_model.dart';
// import '../../privacy/viewmodel/privacy_view_model.dart';
// import '../viewmodel/map_view_model.dart';
// import 'widgets/event_marker.dart';
// import 'widgets/friend_marker.dart';
// import 'widgets/shop_marker.dart';

// class MapScreen extends StatefulWidget {
//   const MapScreen({super.key});

//   @override
//   State<MapScreen> createState() => _MapScreenState();
// }

// class _MapScreenState extends State<MapScreen> {
//   final MapController _mapController = MapController();
//   int _lastHandledCameraVersion = 0;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<PrivacyViewModel>().loadSettings();
//       context.read<MapViewModel>().initializeMap();
//     });
//   }

//   // void _syncCameraIfNeeded(MapViewModel mapVm) {
//   //   if (mapVm.cameraMoveVersion != _lastHandledCameraVersion) {
//   //     _lastHandledCameraVersion = mapVm.cameraMoveVersion;
//   //     WidgetsBinding.instance.addPostFrameCallback((_) {
//   //       if (!mounted) return;
//   //       _mapController.move(mapVm.currentCenter, 16.0);
//   //     });
//   //   }
//   // }

//   void _openEventDetail(EventModel event) {
//     context.push(
//       RouteNames.eventDetail.replaceFirst(':id', event.id),
//       extra: event,
//     );
//   }

//   bool _isZoomedIn = false;
//   static const double _defaultZoom = 15.5;
//   static const double _focusedZoom = 17.8;

//   void _syncCameraIfNeeded(MapViewModel mapVm) {
//     if (mapVm.cameraMoveVersion != _lastHandledCameraVersion) {
//       _lastHandledCameraVersion = mapVm.cameraMoveVersion;
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (!mounted) return;
//         final targetZoom = _isZoomedIn ? _focusedZoom : _defaultZoom;
//         _mapController.moveAndRotate(mapVm.currentCenter, targetZoom, 0.0);
//       });
//     }
//   }

//   Future<void> _toggleLocationZoom(MapViewModel mapVm) async {
//     setState(() {
//       _isZoomedIn = !_isZoomedIn;
//     });
//     final targetZoom = _isZoomedIn ? _focusedZoom : _defaultZoom;
//     _mapController.moveAndRotate(mapVm.currentCenter, targetZoom, 0.0);

//     if (_isZoomedIn) {
//       await mapVm.recenterToMyLocation();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final mapVm = context.watch<MapViewModel>();
//     final privacyVm = context.watch<PrivacyViewModel>();
//     final isGhostMode = privacyVm.isGhostMode;
//     final center = mapVm.currentCenter;
//     final featured = mapVm.featuredLiveEvent;

//     _syncCameraIfNeeded(mapVm);

//     final radarColor =
//         isGhostMode ? AppColors.ghostModePurple : AppColors.primary;

//     return Scaffold(
//       body: Stack(
//         children: [
//           // 1. BẢN ĐỒ TRÀN VIỀN TOÀN MÀN HÌNH (FULL-SCREEN MAP)
//           Positioned.fill(
//             child: ColorFiltered(
//               // Làm dịu nhẹ màu bản đồ giống tông sáng tối giản của ảnh 1
//               colorFilter: const ColorFilter.matrix(<double>[
//                 0.92, 0.04, 0.04, 0, 12,
//                 0.04, 0.92, 0.04, 0, 12,
//                 0.04, 0.04, 0.92, 0, 12,
//                 0,    0,    0,    1, 0,
//               ]),
//               child: FlutterMap(
//                 mapController: _mapController,
//                 options: MapOptions(
//                   initialCenter: center,
//                   initialZoom: 16.0,
//                   onMapEvent: (event) {
//                     if (event is MapEventMoveEnd &&
//                         event.source != MapEventSource.mapController) {
//                       if (_isZoomedIn) {
//                         setState(() => _isZoomedIn = false);
//                       }
//                       mapVm.refreshNearby(
//                         center: event.camera.center,
//                         updateAreaLabel: true,
//                       );
//                     }
//                   },
//                 ),
//                 children: [
//                   TileLayer(
//                     urlTemplate:
//                         'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
//                     userAgentPackageName: 'com.zenzy.app',
//                   ),
//                   CircleLayer(
//                     circles: [
//                       CircleMarker(
//                         point: center,
//                         radius: 65,
//                         color: radarColor.withValues(alpha: 0.12),
//                         borderColor: radarColor.withValues(alpha: 0.25),
//                         borderStrokeWidth: 1.5,
//                       ),
//                     ],
//                   ),
//                   MarkerLayer(
//                     markers: [
//                       // Chấm vị trí hiện tại của bạn
//                       Marker(
//                         point: center,
//                         width: 26,
//                         height: 26,
//                         child: Container(
//                           decoration: BoxDecoration(
//                             color: isGhostMode
//                                 ? AppColors.ghostModePurple
//                                 : const Color(0xFF9CA3AF),
//                             shape: BoxShape.circle,
//                             border: Border.all(color: Colors.white, width: 3),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withValues(alpha: 0.2),
//                                 blurRadius: 6,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       if (!isGhostMode)
//                         ...mapVm.friends.map(
//                           (f) => Marker(
//                             point: LatLng(f.latitude, f.longitude),
//                             width: 64,
//                             height: 66,
//                             child: FriendMarkerWidget(
//                               friend: f,
//                               onTap: () {},
//                             ),
//                           ),
//                         ),
//                       ...mapVm.events.map(
//                         (e) => Marker(
//                           point: LatLng(e.latitude, e.longitude),
//                           width: 46,
//                           height: 46,
//                           child: EventMarkerWidget(
//                             event: e,
//                             onTap: () => _openEventDetail(e),
//                           ),
//                         ),
//                       ),
//                       ...mapVm.shops.map(
//                         (s) => Marker(
//                           point: LatLng(s.latitude, s.longitude),
//                           width: 44,
//                           height: 44,
//                           child: ShopMarkerWidget(
//                             shop: s,
//                             onTap: () => context.push(
//                               RouteNames.shopDetail.replaceFirst(':id', s.id),
//                               extra: s,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // 2. THANH TÌM KIẾM NỔI + 3 NÚT FILTER PHÍA TRÊN (CHUẨN ẢNH 1)
//           Positioned(
//             top: 0,
//             left: 0,
//             right: 0,
//             child: SafeArea(
//               bottom: false,
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Khung Search pill tích hợp 2 nút tròn bên phải
//                     Container(
//                       height: 52,
//                       padding: const EdgeInsets.only(left: 16, right: 6),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(28),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withValues(alpha: 0.08),
//                             blurRadius: 14,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: Row(
//                         children: [
//                           const Icon(
//                             Icons.search_rounded,
//                             color: AppColors.textPrimary,
//                             size: 22,
//                           ),
//                           const SizedBox(width: 10),
//                           const Expanded(
//                             child: Text(
//                               'Search places, events, friend...',
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: TextStyle(
//                                 fontSize: 14.5,
//                                 color: AppColors.textSecondary,
//                                 fontWeight: FontWeight.w400,
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 6),
//                           // Nút tròn tím nhạt (Friends / Ghost Mode)
//                           InkWell(
//                             onTap: () => context.push(RouteNames.privacy),
//                             borderRadius: BorderRadius.circular(20),
//                             child: Container(
//                               width: 38,
//                               height: 38,
//                               decoration: const BoxDecoration(
//                                 color: Color(0xFFEDE9FE),
//                                 shape: BoxShape.circle,
//                               ),
//                               child: Icon(
//                                 isGhostMode
//                                     ? Icons.visibility_off_rounded
//                                     : Icons.people_outline_rounded,
//                                 size: 19,
//                                 color: const Color(0xFF6D28D9),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 6),
//                           // Nút tròn xám nhạt (Privacy / Filter Settings)
//                           InkWell(
//                             onTap: () => context.push(RouteNames.privacy),
//                             borderRadius: BorderRadius.circular(20),
//                             child: Container(
//                               width: 38,
//                               height: 38,
//                               decoration: const BoxDecoration(
//                                 color: Color(0xFFF3F4F6),
//                                 shape: BoxShape.circle,
//                               ),
//                               child: const Icon(
//                                 Icons.tune_rounded,
//                                 size: 19,
//                                 color: AppColors.textPrimary,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),

//                     const SizedBox(height: 12),

//                     // Hàng 3 nút Filter nổi: Friends | Events | Shops
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: Row(
//                         children: [
//                           _FloatingFilterChip(
//                             icon: Icons.people_outline_rounded,
//                             label: 'Friends',
//                             isSelected:
//                                 mapVm.selectedFilter == MapFilterType.friends,
//                             onTap: () => mapVm.setFilter(MapFilterType.friends),
//                           ),
//                           const SizedBox(width: 10),
//                           _FloatingFilterChip(
//                             icon: Icons.calendar_today_outlined,
//                             label: 'Events',
//                             isSelected:
//                                 mapVm.selectedFilter == MapFilterType.events,
//                             onTap: () => mapVm.setFilter(MapFilterType.events),
//                           ),
//                           const SizedBox(width: 10),
//                           _FloatingFilterChip(
//                             icon: Icons.storefront_outlined,
//                             label: 'Shops',
//                             isSelected:
//                                 mapVm.selectedFilter == MapFilterType.shops,
//                             onTap: () => mapVm.setFilter(MapFilterType.shops),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // 3. CỤM DƯỚI BẢN ĐỒ: NÚT ĐỊNH VỊ LẠI + THẺ SỰ KIỆN LIVE EVENT NỔI
//           Positioned(
//             left: 16,
//             right: 16,
//             bottom: 14,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Nút tròn định vị lại GPS
//                 InkWell(
//                   onTap: () => _toggleLocationZoom(mapVm),
//                   borderRadius: BorderRadius.circular(24),
//                   child: Container(
//                     width: 44,
//                     height: 44,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       shape: BoxShape.circle,
//                       border: _isZoomedIn
//                           ? Border.all(color: AppColors.primary, width: 1.5)
//                           : null,
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withValues(alpha: 0.12),
//                           blurRadius: 10,
//                           offset: const Offset(0, 3),
//                         ),
//                       ],
//                     ),
//                     child: Icon(
//                       Icons.my_location_rounded,
//                       size: 21,
//                       color: _isZoomedIn
//                           ? AppColors.primary
//                           : AppColors.textPrimary,
//                     ),
//                   ),
//                 ),

//                 // Thẻ sự kiện nổi phía dưới cùng (giống thẻ Badminton - Join trong ảnh 1)
//                 if (featured != null) ...[
//                   const SizedBox(height: 12),
//                   GestureDetector(
//                     onTap: () => _openEventDetail(featured),
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 14,
//                         vertical: 12,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(22),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withValues(alpha: 0.1),
//                             blurRadius: 16,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             width: 44,
//                             height: 44,
//                             decoration: const BoxDecoration(
//                               color: AppColors.primary,
//                               shape: BoxShape.circle,
//                             ),
//                             child: const Icon(
//                               Icons.local_fire_department_rounded,
//                               color: Colors.white,
//                               size: 24,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   featured.title,
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: const TextStyle(
//                                     fontSize: 15.5,
//                                     fontWeight: FontWeight.w700,
//                                     color: AppColors.textPrimary,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 2),
//                                 Text(
//                                   '${GeoUtils.formatDistance(GeoUtils.distanceInMeters(center.latitude, center.longitude, featured.latitude, featured.longitude))} away · Happening right now',
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: const TextStyle(
//                                     fontSize: 12.5,
//                                     color: AppColors.textSecondary,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           SizedBox(
//                             height: 38,
//                             child: ElevatedButton(
//                               onPressed: () => _openEventDetail(featured),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: AppColors.primary,
//                                 foregroundColor: Colors.white,
//                                 elevation: 0,
//                                 minimumSize: const Size(72, 38),
//                                 padding:
//                                     const EdgeInsets.symmetric(horizontal: 18),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(20),
//                                 ),
//                               ),
//                               child: const Text(
//                                 'View',
//                                 style: TextStyle(
//                                   fontSize: 13.5,
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _FloatingFilterChip extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final bool isSelected;
//   final VoidCallback onTap;

//   const _FloatingFilterChip({
//     required this.icon,
//     required this.label,
//     required this.isSelected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
//         decoration: BoxDecoration(
//           color: isSelected ? AppColors.primary : Colors.white,
//           borderRadius: BorderRadius.circular(22),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withValues(alpha: 0.08),
//               blurRadius: 10,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               icon,
//               size: 16,
//               color: isSelected ? Colors.white : AppColors.textPrimary,
//             ),
//             const SizedBox(width: 6),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//                 color: isSelected ? Colors.white : AppColors.textPrimary,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/geo_utils.dart';
import '../../events/model/event_model.dart';
import '../../privacy/viewmodel/privacy_view_model.dart';
import '../viewmodel/map_view_model.dart';
import 'widgets/event_marker.dart';
import 'widgets/friend_marker.dart';
import 'widgets/shop_marker.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  int _lastHandledCameraVersion = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PrivacyViewModel>().loadSettings();
      context.read<MapViewModel>().initializeMap();
    });
  }

  void _syncCameraIfNeeded(MapViewModel mapVm) {
    if (mapVm.cameraMoveVersion != _lastHandledCameraVersion) {
      _lastHandledCameraVersion = mapVm.cameraMoveVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _mapController.move(mapVm.currentCenter, 16.0);
      });
    }
  }

  void _openEventDetail(EventModel event) {
    context.push(
      RouteNames.eventDetail.replaceFirst(':id', event.id),
      extra: event,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapVm = context.watch<MapViewModel>();
    final privacyVm = context.watch<PrivacyViewModel>();
    final isGhostMode = privacyVm.isGhostMode;
    final center = mapVm.currentCenter;
    final featured = mapVm.featuredLiveEvent;

    _syncCameraIfNeeded(mapVm);

    final radarColor =
        isGhostMode ? AppColors.ghostModePurple : AppColors.primary;

    return Scaffold(
      body: Stack(
        children: [
          // 1. BẢN ĐỒ TRÀN VIỀN TOÀN MÀN HÌNH
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: center,
                initialZoom: 16.0,
                onMapEvent: (event) {
                  if (event is MapEventMoveEnd &&
                      event.source != MapEventSource.mapController) {
                    mapVm.refreshNearby(
                      center: event.camera.center,
                      updateAreaLabel: true,
                    );
                  }
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://mt1.google.com/vt/lyrs=m&hl=vi&x={x}&y={y}&z={z}',
                  userAgentPackageName: 'com.zenzy.app',
                ),
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: center,
                      radius: 65,
                      color: radarColor.withValues(alpha: 0.12),
                      borderColor: radarColor.withValues(alpha: 0.25),
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    // Chấm vị trí hiện tại của bạn
                    Marker(
                      point: center,
                      width: 26,
                      height: 26,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isGhostMode
                              ? AppColors.ghostModePurple
                              : const Color(0xFF3B82F6),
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
                    if (!isGhostMode)
                      ...mapVm.friends.map(
                        (f) => Marker(
                          point: LatLng(f.latitude, f.longitude),
                          width: 64,
                          height: 66,
                          child: FriendMarkerWidget(
                            friend: f,
                            onTap: () => context.push(
                              RouteNames.otherProfile
                                  .replaceFirst(':id', f.user.id),
                            ),
                          ),
                        ),
                      ),
                    ...mapVm.events.map(
                      (e) => Marker(
                        point: LatLng(e.latitude, e.longitude),
                        width: 46,
                        height: 46,
                        child: EventMarkerWidget(
                          event: e,
                          onTap: () => _openEventDetail(e),
                        ),
                      ),
                    ),
                    ...mapVm.shops.map(
                      (s) => Marker(
                        point: LatLng(s.latitude, s.longitude),
                        width: 44,
                        height: 44,
                        child: ShopMarkerWidget(
                          shop: s,
                          onTap: () => context.push(
                            RouteNames.shopDetail.replaceFirst(':id', s.id),
                            extra: s,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. THANH TÌM KIẾM NỔI + 3 NÚT FILTER PHÍA TRÊN
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 52,
                      padding: const EdgeInsets.only(left: 16, right: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => context.push(RouteNames.mapSearch),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.search_rounded,
                                    color: AppColors.textPrimary,
                                    size: 22,
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Search places, events, friend...',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Nút tròn tím nhạt mở danh sách Nearby
                          InkWell(
                            onTap: () => context.push(RouteNames.nearby),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: Color(0xFFEDE9FE),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isGhostMode
                                    ? Icons.visibility_off_rounded
                                    : Icons.people_outline_rounded,
                                size: 19,
                                color: const Color(0xFF6D28D9),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Nút tròn xám nhạt mở Location Privacy
                          InkWell(
                            onTap: () => context.push(RouteNames.privacy),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF3F4F6),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.tune_rounded,
                                size: 19,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Hàng 3 nút Filter nổi: Friends | Events | Shops
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FloatingFilterChip(
                            icon: Icons.people_outline_rounded,
                            label: 'Friends',
                            isSelected:
                                mapVm.selectedFilter == MapFilterType.friends,
                            onTap: () => mapVm.setFilter(MapFilterType.friends),
                          ),
                          const SizedBox(width: 10),
                          _FloatingFilterChip(
                            icon: Icons.calendar_today_outlined,
                            label: 'Events',
                            isSelected:
                                mapVm.selectedFilter == MapFilterType.events,
                            onTap: () => mapVm.setFilter(MapFilterType.events),
                          ),
                          const SizedBox(width: 10),
                          _FloatingFilterChip(
                            icon: Icons.storefront_outlined,
                            label: 'Shops',
                            isSelected:
                                mapVm.selectedFilter == MapFilterType.shops,
                            onTap: () => mapVm.setFilter(MapFilterType.shops),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. CỤM DƯỚI BẢN ĐỒ: NÚT ĐỊNH VỊ LẠI + THẺ SỰ KIỆN LIVE EVENT NỔI
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () => mapVm.recenterToMyLocation(),
                  borderRadius: BorderRadius.circular(24),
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

                if (featured != null) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _openEventDetail(featured),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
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
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.local_fire_department_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  featured.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${GeoUtils.formatDistance(GeoUtils.distanceInMeters(center.latitude, center.longitude, featured.latitude, featured.longitude))} away · Happening right now',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 38,
                            child: ElevatedButton(
                              onPressed: () => _openEventDetail(featured),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size(72, 38),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: const Text(
                                'Join',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingFilterChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FloatingFilterChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}