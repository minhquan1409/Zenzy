import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/geo_utils.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../../map/viewmodel/map_view_model.dart';
import '../model/event_model.dart';
import '../viewmodel/event_detail_view_model.dart';

class EventDetailScreen extends StatefulWidget {
  final String eventId;
  final EventModel? initialEvent;

  const EventDetailScreen({
    super.key,
    required this.eventId,
    this.initialEvent,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final myId = context.read<AuthViewModel>().currentUser?.id ?? '';
      context.read<EventDetailViewModel>().loadDetail(
            widget.eventId,
            myId,
            initial: widget.initialEvent,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EventDetailViewModel>();
    final mapVm = context.watch<MapViewModel>();
    final event = vm.event ?? widget.initialEvent;

    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Event Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final distance = GeoUtils.formatDistance(
      GeoUtils.distanceInMeters(
        mapVm.currentCenter.latitude,
        mapVm.currentCenter.longitude,
        event.latitude,
        event.longitude,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Event Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (vm.myStatus == 'HOST')
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              tooltip: 'Cancel Event',
              onPressed: () async {
                final ok = await vm.cancelEvent();
                if (ok && context.mounted) {
                  await mapVm.refreshNearby();
                  if (context.mounted) context.pop();
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: event.isLive
                              ? AppColors.primaryLight
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          event.isLive ? '● LIVE PIN' : event.type,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: event.isLive
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$distance away',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${event.participantsCount}/${event.maxParticipants ?? "∞"} spots',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined,
                          size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          event.placeName.isNotEmpty
                              ? event.placeName
                              : 'Pinned location on map',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      Text(
                        '${DateFormat('HH:mm, dd/MM').format(event.startTime.toLocal())} – ${DateFormat('HH:mm').format(event.endTime.toLocal())}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (event.description.isNotEmpty) ...[
                    const Divider(height: 24),
                    Text(
                      event.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Danh sách thành viên đã tham gia
            if (vm.approvedMembers.isNotEmpty) ...[
              const Text(
                'Participants',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ...vm.approvedMembers.map(
                (m) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFECEEF2)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.primaryLight,
                        child: Text(
                          m.displayName[0].toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          m.displayName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (m.role == 'HOST')
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'HOST',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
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
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: _buildBottomAction(context, vm, event),
        ),
      ),
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    EventDetailViewModel vm,
    EventModel event,
  ) {
    if (vm.myStatus == 'HOST') {
      return SizedBox(
        height: 50,
        child: ElevatedButton.icon(
          onPressed: () async {
            await context.push(
              RouteNames.eventManageRequests.replaceFirst(':id', event.id),
            );
            if (context.mounted) {
              final myId = context.read<AuthViewModel>().currentUser?.id ?? '';
              vm.loadDetail(event.id, myId, initial: event);
            }
          },
          icon: const Icon(Icons.group_add_rounded),
          label: Text(
            vm.pendingCount > 0
                ? 'Manage Join Requests (${vm.pendingCount} pending)'
                : 'Manage Join Requests',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    if (vm.myStatus == 'APPROVED') {
      return SizedBox(
        height: 50,
        child: ElevatedButton.icon(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.chat_bubble_rounded),
          label: const Text('Approved · Joined Event'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
        ),
      );
    }

    if (vm.myStatus == 'PENDING') {
      return SizedBox(
        height: 50,
        child: OutlinedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.hourglass_top_rounded),
          label: const Text('Pending Host Approval'),
        ),
      );
    }

    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        onPressed: vm.isSubmitting
            ? null
            : () async {
                final ok = await vm.requestJoin();
                if (ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã gửi yêu cầu tham gia tới Host!'),
                    ),
                  );
                } else if (vm.errorMessage != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(vm.errorMessage!),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(
          vm.isSubmitting ? 'Sending Request...' : 'Request to Join',
          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}