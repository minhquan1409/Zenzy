import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../model/event_model.dart';

class _MyEventEntry {
  final EventModel event;
  final String? participationStatus;

  const _MyEventEntry({
    required this.event,
    this.participationStatus,
  });
}

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  int _tabIndex = 0; // 0: Hosting, 1: Joined
  bool _isLoading = true;
  List<_MyEventEntry> _hosting = [];
  List<_MyEventEntry> _joined = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMyEvents();
    });
  }

  Future<void> _loadMyEvents() async {
    setState(() => _isLoading = true);
    try {
      final apiClient = context.read<ApiClient>();
      final myUserId = context.read<AuthViewModel>().currentUser?.id ?? '';
      final response = await apiClient.dio.get<dynamic>(ApiEndpoints.myEvents);
      final raw = response.data;

      final hostingList = <_MyEventEntry>[];
      final joinedList = <_MyEventEntry>[];

      if (raw is Map &&
          (raw['hosting'] is List ||
              raw['hosted'] is List ||
              raw['joined'] is List)) {
        final rawHosting =
            (raw['hosting'] as List?) ?? (raw['hosted'] as List?) ?? const [];
        final rawJoined = (raw['joined'] as List?) ?? const [];

        for (final item in rawHosting.whereType<Map<String, dynamic>>()) {
          final parsed = _tryParseEntry(item, myUserId, fallbackRole: 'HOST');
          if (parsed != null) hostingList.add(parsed);
        }
        for (final item in rawJoined.whereType<Map<String, dynamic>>()) {
          final parsed = _tryParseEntry(item, myUserId, fallbackRole: 'MEMBER');
          if (parsed != null) joinedList.add(parsed);
        }
      } else {
        List<dynamic> items = [];
        if (raw is Map) {
          if (raw['items'] is List) {
            items = raw['items'] as List;
          } else if (raw['data'] is List) {
            items = raw['data'] as List;
          } else if (raw['data'] is Map && raw['data']['items'] is List) {
            items = raw['data']['items'] as List;
          }
        } else if (raw is List) {
          items = raw;
        }

        for (final item in items.whereType<Map<String, dynamic>>()) {
          final parsed = _tryParseEntry(item, myUserId);
          if (parsed == null) continue;

          final role = (item['role'] ??
                  item['participation_role'] ??
                  item['my_status'] ??
                  '')
              .toString()
              .toUpperCase();
          final isHost = role == 'HOST' ||
              role == 'HOSTING' ||
              (myUserId.isNotEmpty && parsed.event.hostId == myUserId);

          if (isHost) {
            hostingList.add(parsed);
          } else {
            joinedList.add(parsed);
          }
        }
      }

      if (mounted) {
        setState(() {
          _hosting = hostingList;
          _joined = joinedList;
        });
      }
    } catch (e) {
      debugPrint('GET /me/events ERROR: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  _MyEventEntry? _tryParseEntry(
    Map<String, dynamic> rawItem,
    String myUserId, {
    String? fallbackRole,
  }) {
    try {
      final eventMap = rawItem['event'] is Map<String, dynamic>
          ? rawItem['event'] as Map<String, dynamic>
          : rawItem;

      final id =
          (eventMap['id'] ?? eventMap['_id'] ?? rawItem['event_id'] ?? '')
              .toString();
      if (id.isEmpty) return null;

      final roleStr = (rawItem['role'] ?? rawItem['my_status'] ?? fallbackRole ?? '')
          .toString()
          .toUpperCase();
      final hostId = (eventMap['host_id'] ??
              (eventMap['host'] is Map ? eventMap['host']['id'] : null) ??
              (roleStr == 'HOST' ? myUserId : ''))
          .toString();

      final startTime = eventMap['start_time'] != null
          ? DateTime.tryParse(eventMap['start_time'].toString()) ??
              DateTime.now()
          : DateTime.now();
      final endTime = eventMap['end_time'] != null
          ? DateTime.tryParse(eventMap['end_time'].toString()) ??
              startTime.add(const Duration(hours: 1))
          : startTime.add(const Duration(hours: 1));

      final event = EventModel(
        id: id,
        hostId: hostId,
        title: (eventMap['title'] ?? 'Event').toString(),
        type: (eventMap['type'] ?? 'EVENT').toString(),
        description: (eventMap['description'] ?? '').toString(),
        latitude: (eventMap['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (eventMap['longitude'] as num?)?.toDouble() ?? 0.0,
        placeName: (eventMap['place_name'] ?? '').toString(),
        startTime: startTime,
        endTime: endTime,
        isLive: eventMap['is_live'] == true,
        maxParticipants: (eventMap['max_participants'] as num?)?.toInt(),
        participantsCount:
            (eventMap['participants_count'] as num?)?.toInt() ?? 0,
        spotsLeft: (eventMap['spots_left'] as num?)?.toInt(),
        audience: (eventMap['audience'] ?? 'EVERYONE').toString(),
        status: (eventMap['status'] ?? 'OPEN').toString(),
      );

      final rawPartStatus = (rawItem['participation_status'] ??
              rawItem['participant_status'] ??
              rawItem['request_status'] ??
              rawItem['my_status'] ??
              fallbackRole)
          ?.toString()
          .toUpperCase();

      return _MyEventEntry(
        event: event,
        participationStatus: rawPartStatus,
      );
    } catch (e) {
      debugPrint('PARSE EVENT ITEM ERROR: $e | ITEM: $rawItem');
      return null;
    }
  }

  String _formatEventTime(DateTime startUtc, DateTime endUtc) {
    final start = startUtc.toLocal();
    final end = endUtc.toLocal();
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));
    final eventDay = DateTime(start.year, start.month, start.day);

    final String dayLabel;
    if (eventDay == today) {
      dayLabel = 'Today';
    } else if (eventDay == yesterday) {
      dayLabel = 'Yesterday';
    } else if (eventDay == tomorrow) {
      dayLabel = 'Tomorrow';
    } else {
      dayLabel = DateFormat('dd MMM').format(start);
    }

    final startStr = DateFormat('HH:mm').format(start);
    final endStr = DateFormat('HH:mm').format(end);
    return '$dayLabel, $startStr \u2013 $endStr';
  }

  @override
  Widget build(BuildContext context) {
    final currentList = _tabIndex == 0 ? _hosting : _joined;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.pop(),
        ),
        titleSpacing: 4,
        title: const Text(
          'My events',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFECEEF2), width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _EventTabItem(
                  label: 'Hosting',
                  selected: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                const SizedBox(width: 24),
                _EventTabItem(
                  label: 'Joined',
                  selected: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadMyEvents,
              child: currentList.isEmpty
                  ? ListView(
                      children: [
                        const SizedBox(height: 150),
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 68,
                                height: 68,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEDE9FE),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.event_available_rounded,
                                  size: 32,
                                  color: Color(0xFF7C69EF),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                _tabIndex == 0
                                    ? 'No hosted events yet'
                                    : 'No joined events yet',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _tabIndex == 0
                                    ? 'Tap + below to create your first event.'
                                    : 'Explore the map to join events nearby.',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      itemCount: currentList.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, idx) {
                        final entry = currentList[idx];
                        final e = entry.event;
                        return _MyEventCard(
                          event: e,
                          timeLabel: _formatEventTime(e.startTime, e.endTime),
                          showParticipationBadge: _tabIndex == 1,
                          participationStatus: entry.participationStatus,
                          onTap: () async {
                            await context.push(
                              RouteNames.eventDetail.replaceFirst(':id', e.id),
                              extra: e,
                            );
                            if (mounted) _loadMyEvents();
                          },
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push(RouteNames.createEvent);
          if (mounted) _loadMyEvents();
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}

class _EventTabItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _EventTabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected
                    ? AppColors.textPrimary
                    : const Color(0xFF7C69EF),
              ),
            ),
          ),
          Container(
            height: 3.5,
            width: 26,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyEventCard extends StatelessWidget {
  final EventModel event;
  final String timeLabel;
  final bool showParticipationBadge;
  final String? participationStatus;
  final VoidCallback onTap;

  const _MyEventCard({
    required this.event,
    required this.timeLabel,
    required this.showParticipationBadge,
    this.participationStatus,
    required this.onTap,
  });

  (String, Color, Color) _eventStatusStyle(String rawStatus) {
    switch (rawStatus.toUpperCase()) {
      case 'CANCELLED':
        return ('Cancelled', const Color(0xFFFFE4E6), AppColors.primary);
      case 'ENDED':
        return ('Ended', const Color(0xFFE9EDF5), const Color(0xFF64748B));
      case 'FULL':
        return ('Full', const Color(0xFFEDE9FE), const Color(0xFF7C3AED));
      default:
        return ('Open', const Color(0xFFDCFCE7), const Color(0xFF16A34A));
    }
  }

  (String, Color, Color)? _participationStyle(String? status) {
    if (status == null || status.isEmpty || status == 'HOST') return null;
    switch (status.toUpperCase()) {
      case 'PENDING':
        return ('Pending', const Color(0xFFFEF3C7), const Color(0xFFD97706));
      case 'APPROVED':
        return ('Approved', const Color(0xFFDCFCE7), const Color(0xFF16A34A));
      case 'REJECTED':
        return ('Rejected', const Color(0xFFFFE4E6), AppColors.primary);
      case 'LEFT':
        return ('Left', const Color(0xFFE9EDF5), const Color(0xFF64748B));
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventBadge = _eventStatusStyle(event.status);
    final partBadge = showParticipationBadge
        ? _participationStyle(participationStatus)
        : null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFECEEF2)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFF7C69EF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_available_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    timeLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _StatusPill(
                        label: eventBadge.$1,
                        bgColor: eventBadge.$2,
                        textColor: eventBadge.$3,
                      ),
                      if (partBadge != null)
                        _StatusPill(
                          label: partBadge.$1,
                          bgColor: partBadge.$2,
                          textColor: partBadge.$3,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const _StatusPill({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}