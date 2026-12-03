import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../features/auth/view/login_screen.dart';
import '../../features/auth/view/register_screen.dart';
import '../../features/auth/view/splash_screen.dart';
import '../../features/auth/viewmodel/auth_view_model.dart';
import '../../features/events/model/event_model.dart';
import '../../features/events/view/create_event_screen.dart';
import '../../features/events/view/event_detail_screen.dart';
import '../../features/events/view/event_list_screen.dart';
import '../../features/events/view/manage_requests_screen.dart';
import '../../features/map/view/map_screen.dart';
import '../../features/privacy/view/privacy_settings_screen.dart';
import '../../features/shops/model/shop_model.dart';
import '../../features/shops/view/create_flash_deal_screen.dart';
import '../../features/shops/view/create_shop_screen.dart';
import '../../features/shops/view/my_shop_screen.dart';
import '../../features/shops/view/shop_detail_screen.dart';
import '../../features/feed/model/post_model.dart';
import '../../features/feed/view/create_post_screen.dart';
import '../../features/feed/view/feed_screen.dart';
import '../../features/feed/view/post_detail_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import '../../features/profile/view/edit_profile_screen.dart';
import '../../features/profile/view/other_profile_screen.dart';
import '../../features/friends/view/add_friend_screen.dart';
import '../../features/privacy/view/blocklist_screen.dart';
import '../../features/friends/view/friends_screen.dart';
import '../../chat/view/conversations_screen.dart';
import '../../chat/view/chat_room_screen.dart';
import '../../chat/model/conversation_model.dart';
import '../../features/notifications/view/notifications_screen.dart';
import '../../features/notifications/view/notification_settings_screen.dart';
import '../../features/map/view/search_screen.dart';
import '../../features/map/view/widgets/nearby_sheet.dart';

import '../theme/app_colors.dart';
import '../widgets/main_scaffold.dart';
import 'route_names.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');
  static GoRouter? _router;

  static GoRouter getRouter(AuthViewModel authViewModel) {
    return _router ??= GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: RouteNames.splash,
      refreshListenable: authViewModel,
      redirect: (context, state) {
        final authVm = context.read<AuthViewModel>();
        final loc = state.matchedLocation;
        final isSplash = loc == RouteNames.splash;
        final isAuthRoute =
            loc == RouteNames.login || loc == RouteNames.register;

        if (isSplash) return null;

        if (!authVm.isAuthenticated && !isAuthRoute) {
          return RouteNames.login;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: RouteNames.splash,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: RouteNames.login,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: RouteNames.register,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: RouteNames.privacy,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const PrivacySettingsScreen(),
        ),
        
        GoRoute(
          path: RouteNames.mapSearch,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const SearchScreen(),
        ),
        GoRoute(
          path: RouteNames.nearby,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const NearbyScreen(),
        ),
        // Events & Live Pins
        GoRoute(
          path: RouteNames.events,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const EventListScreen(),
        ),
        GoRoute(
          path: RouteNames.createEvent,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final isLive = state.uri.queryParameters['mode'] != 'scheduled';
            return CreateEventScreen(initialIsLive: isLive);
          },
        ),
        GoRoute(
          path: RouteNames.eventDetail,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final initial = state.extra as EventModel?;
            return EventDetailScreen(eventId: id, initialEvent: initial);
          },
        ),
        GoRoute(
          path: RouteNames.eventManageRequests,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return ManageRequestsScreen(eventId: id);
          },
        ),

        // Shops & Flash Deals
        GoRoute(
          path: RouteNames.myShops,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const MyShopScreen(),
        ),
        GoRoute(
          path: RouteNames.createShop,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const CreateShopScreen(),
        ),
        GoRoute(
          path: RouteNames.shopDetail,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final initial = state.extra as ShopModel?;
            return ShopDetailScreen(shopId: id, initialShop: initial);
          },
        ),
        GoRoute(
          path: RouteNames.createFlashDeal,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return CreateFlashDealScreen(shopId: id);
          },
        ),

        // Community Feed (full-screen, đè lên trên bottom bar)
        GoRoute(
          path: RouteNames.createPost,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const CreatePostScreen(),
        ),
        GoRoute(
          path: RouteNames.postDetail,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final initial = state.extra as PostModel?;
            return PostDetailScreen(postId: id, initialPost: initial);
          },
        ),

        // Profile, Friends & Blocklist
        GoRoute(
          path: RouteNames.editProfile,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const EditProfileScreen(),
        ),
        GoRoute(
          path: RouteNames.otherProfile,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) =>
              OtherProfileScreen(userId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: RouteNames.friends,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const FriendsScreen(),
        ),
        GoRoute(
          path: RouteNames.addFriend,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const AddFriendScreen(),
        ),
        GoRoute(
          path: RouteNames.blocklist,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const BlocklistScreen(),
        ),

        // Chat Room 
        GoRoute(
          path: RouteNames.chatRoom,
          parentNavigatorKey: rootNavigatorKey,
          builder: (_, state) {
            final id = state.pathParameters['id'] ?? '';
            final conv = state.extra is ConversationModel
                ? state.extra as ConversationModel
                : null;
            return ChatRoomScreen(conversationId: id, conversation: conv);
          },
        ),

        // Notifications
        GoRoute(
          path: RouteNames.notifications,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const NotificationsScreen(),
        ),
        GoRoute(
          path: RouteNames.notificationSettings,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const NotificationSettingsScreen(),
        ),

        // Main 5-tab Shell (Map, Feed, [+], Chat, Profile)
        ShellRoute(
          builder: (context, state, child) {
            final loc = state.matchedLocation;
            int currentIndex = 0;
            if (loc.startsWith(RouteNames.feed)) {
              currentIndex = 1;
            } else if (loc.startsWith(RouteNames.chat)) {
              currentIndex = 3;
            } else if (loc.startsWith(RouteNames.profile)) {
              currentIndex = 4;
            }

            return MainScaffold(
              currentIndex: currentIndex,
              onCreatePressed: () => _showCreateSheet(context),
              onTabSelected: (index) {
                if (index == 2) {
                  _showCreateSheet(context);
                  return;
                }
                switch (index) {
                  case 0:
                    context.go(RouteNames.map);
                    break;
                  case 1:
                    context.go(RouteNames.feed);
                    break;
                  case 3:
                    context.go(RouteNames.chat);
                    break;
                  case 4:
                    context.go(RouteNames.profile);
                    break;
                }
              },
              child: child,
            );
          },
          routes: [
            GoRoute(
              path: RouteNames.map,
              builder: (context, state) => const MapScreen(),
            ),
            GoRoute(
              path: RouteNames.feed,
              builder: (context, state) => const FeedScreen(),
            ),
            GoRoute(
              path: RouteNames.chat,
              builder: (context, state) => const ConversationsScreen(),
            ),
            GoRoute(
              path: RouteNames.profile,
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    );
  }

  static void _showCreateSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Create',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                _CreateOptionTile(
                  icon: Icons.local_fire_department_outlined,
                  title: 'Live Pin',
                  subtitle: 'Happening now, nearby people can join',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    Future.microtask(() => rootNavigatorKey.currentContext
                        ?.push('${RouteNames.createEvent}?mode=live'));
                  },
                ),
                const SizedBox(height: 12),
                _CreateOptionTile(
                  icon: Icons.edit_calendar_outlined,
                  title: 'Scheduled event',
                  subtitle: 'Pick a date, time and place',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    Future.microtask(() => rootNavigatorKey.currentContext
                        ?.push('${RouteNames.createEvent}?mode=scheduled'));
                  },
                ),
                const SizedBox(height: 12),
                _CreateOptionTile(
                  icon: Icons.edit_outlined,
                  title: 'Post',
                  subtitle: 'Share with your community feed',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    Future.microtask(() => rootNavigatorKey.currentContext
                        ?.push(RouteNames.createPost));
                  },
                ),
                const SizedBox(height: 12),
                _CreateOptionTile(
                  icon: Icons.storefront_outlined,
                  title: 'Shop',
                  subtitle: 'List your shop and flash deals',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    Future.microtask(() => rootNavigatorKey.currentContext
                        ?.push(RouteNames.createShop));
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CreateOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _CreateOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFECEEF2)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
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