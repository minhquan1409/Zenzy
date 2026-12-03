import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import '../../features/auth/repository/auth_repository.dart';
import '../../features/auth/service/auth_api_service.dart';
import '../../features/auth/viewmodel/auth_view_model.dart';
import '../../features/map/repository/map_repository.dart';
import '../../features/map/service/map_api_service.dart';
import '../../features/map/viewmodel/map_view_model.dart';
import '../../features/privacy/repository/privacy_repository.dart';
import '../../features/privacy/service/privacy_api_service.dart';
import '../../features/privacy/viewmodel/privacy_view_model.dart';
import '../../features/events/repository/event_repository.dart';
import '../../features/events/service/event_api_service.dart';
import '../../features/events/viewmodel/create_event_view_model.dart';
import '../../features/events/viewmodel/event_detail_view_model.dart';
import '../../features/events/viewmodel/event_list_view_model.dart';
import '../../features/events/viewmodel/manage_requests_view_model.dart';
import '../../features/shops/repository/shop_repository.dart';
import '../../features/shops/service/shop_api_service.dart';
import '../../features/shops/viewmodel/create_shop_view_model.dart';
import '../../features/shops/viewmodel/flash_deal_view_model.dart';
import '../../features/shops/viewmodel/my_shop_view_model.dart';
import '../../features/shops/viewmodel/shop_detail_view_model.dart';
import '../../features/feed/repository/post_repository.dart';
import '../../features/feed/service/post_api_service.dart';
import '../../features/feed/viewmodel/post_detail_view_model.dart';
import '../../features/feed/viewmodel/create_post_view_model.dart';
import '../../features/feed/viewmodel/feed_view_model.dart';
import '../../features/notifications/repository/notification_repository.dart';
import '../../features/notifications/service/notification_api_service.dart';
import '../../features/notifications/viewmodel/notifications_view_model.dart';


import '../../features/map/viewmodel/search_view_model.dart';
import '../../features/profile/repository/profile_repository.dart';
import '../../features/profile/service/profile_api_service.dart';
import '../../features/profile/viewmodel/profile_view_model.dart';
import '../../features/friends/repository/friend_repository.dart';
import '../../features/friends/service/friend_api_service.dart';
import '../../features/friends/viewmodel/friends_view_model.dart';
import '../../features/friends/viewmodel/add_friend_view_model.dart';
import '../../services/background_location_service.dart';
import '../../services/connectivity_service.dart';
import '../../services/local_database_service.dart';
import '../../services/location_service.dart';
import '../../services/outbox_service.dart';
import '../../services/permission_service.dart';
import '../../services/preferences_service.dart';
import '../../services/push_service.dart';
import '../../services/secure_storage_service.dart';
import '../../services/socket_service.dart';
import '../../services/upload_service.dart';
import '../network/api_client.dart';
import '../../chat/repository/chat_repository.dart';
import '../../chat/service/chat_api_service.dart';
import '../../chat/viewmodel/chat_room_view_model.dart';
import '../../chat/viewmodel/conversations_view_model.dart';

class AppProviders {
  static List<SingleChildWidget> build({
    required PreferencesService preferencesService,
    required LocalDatabaseService localDatabaseService,
    required ConnectivityService connectivityService,
  }) {
    final secureStorage = SecureStorageService();
    final apiClient = ApiClient(secureStorage);
    final socketService = SocketService();
    final pushService = PushService(apiClient);
    final outboxService = OutboxService(localDatabaseService, apiClient);
    final locationService = LocationService();
    final permissionService = PermissionService();
    final uploadService = UploadService(apiClient);
    final eventRepository = EventRepository(EventApiService(apiClient));
    final bgLocationService = BackgroundLocationService(
      locationService,
      preferencesService,
      apiClient,
    );

    final authApiService = AuthApiService(apiClient);
    final authRepository = AuthRepository(
      apiService: authApiService,
      secureStorage: secureStorage,
      localDb: localDatabaseService,
      socketService: socketService,
      pushService: pushService,
    );

    final mapRepository = MapRepository(
      MapApiService(apiClient),
      localDatabaseService,
    );
    final privacyRepository = PrivacyRepository(
      PrivacyApiService(apiClient),
      preferencesService,
    );

    final shopRepository = ShopRepository(ShopApiService(apiClient));
    final postRepository = PostRepository(PostApiService(apiClient));
    final profileRepository = ProfileRepository(ProfileApiService(apiClient));
    final friendRepository = FriendRepository(FriendApiService(apiClient));

    final chatApiService = ChatApiService(apiClient);
    final chatRepository = ChatRepository(chatApiService);
    final notificationApiService = NotificationApiService(apiClient);
    final notificationRepository = NotificationRepository(notificationApiService);

    return [
      Provider<SecureStorageService>.value(value: secureStorage),
      Provider<PreferencesService>.value(value: preferencesService),
      Provider<LocalDatabaseService>.value(value: localDatabaseService),
      Provider<ConnectivityService>.value(value: connectivityService),
      Provider<ApiClient>.value(value: apiClient),
      Provider<SocketService>.value(value: socketService),
      Provider<PushService>.value(value: pushService),
      Provider<OutboxService>.value(value: outboxService),
      Provider<LocationService>.value(value: locationService),
      Provider<PermissionService>.value(value: permissionService),
      Provider<UploadService>.value(value: uploadService),
      Provider<BackgroundLocationService>.value(value: bgLocationService),
      ChangeNotifierProvider<AuthViewModel>(
        create: (_) => AuthViewModel(authRepository),
      ),
      ChangeNotifierProvider<MapViewModel>(
        create: (_) => MapViewModel(
          mapRepository: mapRepository,
          locationService: locationService,
          socketService: socketService,
          connectivityService: connectivityService,
        ),
      ),
      ChangeNotifierProvider<PrivacyViewModel>(
        create: (_) => PrivacyViewModel(privacyRepository, bgLocationService),
      ),
      ChangeNotifierProvider<CreateEventViewModel>(
        create: (_) => CreateEventViewModel(eventRepository),
      ),
      ChangeNotifierProvider<EventDetailViewModel>(
        create: (_) => EventDetailViewModel(eventRepository),
      ),
      ChangeNotifierProvider<ManageRequestsViewModel>(
        create: (_) => ManageRequestsViewModel(eventRepository),
      ),
      ChangeNotifierProvider<EventListViewModel>(
        create: (_) => EventListViewModel(eventRepository),
      ),
      ChangeNotifierProvider<CreateShopViewModel>(
        create: (_) => CreateShopViewModel(shopRepository),
      ),
      ChangeNotifierProvider<ShopDetailViewModel>(
        create: (_) => ShopDetailViewModel(shopRepository),
      ),
      ChangeNotifierProvider<MyShopViewModel>(
        create: (_) => MyShopViewModel(shopRepository),
      ),
      ChangeNotifierProvider<FlashDealViewModel>(
        create: (_) => FlashDealViewModel(shopRepository),
      ),
      ChangeNotifierProvider<FeedViewModel>(
        create: (_) => FeedViewModel(postRepository),
      ),
      ChangeNotifierProvider<CreatePostViewModel>(
        create: (_) => CreatePostViewModel(postRepository),
      ),
      ChangeNotifierProvider<PostDetailViewModel>(
        create: (_) => PostDetailViewModel(postRepository),
      ),
      ChangeNotifierProvider<ProfileViewModel>(
        create: (_) => ProfileViewModel(profileRepository),
      ),
      ChangeNotifierProvider<FriendsViewModel>(
        create: (_) => FriendsViewModel(friendRepository),
      ),
      ChangeNotifierProvider<AddFriendViewModel>(
        create: (_) => AddFriendViewModel(friendRepository),
      ),
      Provider<ProfileRepository>.value(value: profileRepository),
      ChangeNotifierProvider<ProfileViewModel>(
        create: (_) => ProfileViewModel(profileRepository),
      ),
      Provider<ChatRepository>.value(value: chatRepository),
      ChangeNotifierProvider<ConversationsViewModel>(
        create: (_) => ConversationsViewModel(chatRepository),
      ),
      ChangeNotifierProvider<ChatRoomViewModel>(
        create: (_) => ChatRoomViewModel(chatRepository),
      ),
      Provider<NotificationRepository>.value(value: notificationRepository),
        ChangeNotifierProvider<NotificationsViewModel>(
          create: (_) => NotificationsViewModel(notificationRepository),
      ),
      ChangeNotifierProvider<SearchViewModel>(
        create: (_) => SearchViewModel(mapRepository, friendRepository),
      ),
    ];
  }
}