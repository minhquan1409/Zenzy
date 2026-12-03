import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/socket_service.dart';
import '../model/notification_model.dart';
import '../viewmodel/notifications_view_model.dart';


class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  StreamSubscription? _socketSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationsViewModel>().loadNotifications();
      _bindSocket();
    });
  }

  void _bindSocket() {
    final socketService = context.read<SocketService>();
    _socketSub?.cancel();
    _socketSub = socketService.onNotificationNew.listen((data) {
      if (!mounted) return;
      context.read<NotificationsViewModel>().onIncomingNotification(data);
    });
  }

  @override
  void dispose() {
    _socketSub?.cancel();
    super.dispose();
  }

  void _handleTap(NotificationModel item) {
    context.read<NotificationsViewModel>().markAsRead(item.id);

    final eventId = item.data['event_id']?.toString();
    final postId = item.data['post_id']?.toString();
    final shopId = item.data['shop_id']?.toString();
    final convId = item.data['conversation_id']?.toString();
    final userId = item.data['user_id']?.toString() ?? item.actorId;

    if (eventId != null && eventId.isNotEmpty) {
      context.push(RouteNames.eventDetail.replaceFirst(':id', eventId));
    } else if (postId != null && postId.isNotEmpty) {
      context.push(RouteNames.postDetail.replaceFirst(':id', postId));
    } else if (shopId != null && shopId.isNotEmpty) {
      context.push(RouteNames.shopDetail.replaceFirst(':id', shopId));
    } else if (convId != null && convId.isNotEmpty) {
      context.push(RouteNames.chatRoom.replaceFirst(':id', convId));
    } else if (item.type.contains('FRIEND')) {
      context.push(RouteNames.friends);
    } else if (userId != null && userId.isNotEmpty) {
      context.push(RouteNames.otherProfile.replaceFirst(':id', userId));
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}';
  }

  IconData _iconForType(String type) {
    if (type.contains('FRIEND')) return Icons.person_add_alt_1_rounded;
    if (type.contains('EVENT')) return Icons.local_fire_department_rounded;
    if (type.contains('POST') || type.contains('LIKE') || type.contains('COMMENT')) {
      return Icons.favorite_rounded;
    }
    if (type.contains('DEAL') || type.contains('SHOP')) {
      return Icons.local_offer_rounded;
    }
    if (type.contains('CHAT') || type.contains('MESSAGE')) {
      return Icons.chat_bubble_rounded;
    }
    return Icons.notifications_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationsViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
        ),
        actions: [
          if (vm.unreadCount > 0)
            TextButton(
              onPressed: vm.markAllAsRead,
              child: const Text(
                'Read all',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: const Icon(
                Icons.settings_outlined,
                color: AppColors.textPrimary,
              ),
              onPressed: () => context.push(RouteNames.notificationSettings),
            ),
          ),
        ],
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: vm.loadNotifications,
              child: vm.notifications.isEmpty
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
                                  Icons.notifications_none_rounded,
                                  size: 32,
                                  color: Color(0xFF7C69EF),
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'No notifications yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Updates about friends, events and deals appear here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: vm.notifications.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, indent: 74),
                      itemBuilder: (_, idx) {
                        final item = vm.notifications[idx];
                        return InkWell(
                          onTap: () => _handleTap(item),
                          child: Container(
                            color: item.isRead
                                ? Colors.white
                                : const Color(0xFFF6F4FF),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEDE9FE),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _iconForType(item.type),
                                    color: const Color(0xFF7C69EF),
                                    size: 21,
                                  ),
                                //   CircleAvatar(
                                //   radius: 22,
                                //   backgroundColor: const Color(0xFFEDE9FE),
                                //   backgroundImage: item.actorAvatarUrl != null
                                //       ? NetworkImage(item.actorAvatarUrl!)
                                //       : null,
                                //   child: item.actorAvatarUrl == null
                                //       ? Icon(
                                //           _iconForType(item.type),
                                //           color: const Color(0xFF7C69EF),
                                //           size: 21,
                                //         )
                                //       : null,
                                // ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: item.isRead
                                              ? FontWeight.w600
                                              : FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      if (item.body.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          item.body,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 5),
                                      Text(
                                        _timeAgo(item.createdAt),
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: Color(0xFF94A3B8),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!item.isRead)
                                  Container(
                                    margin: const EdgeInsets.only(
                                      left: 8,
                                      top: 6,
                                    ),
                                    width: 9,
                                    height: 9,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}