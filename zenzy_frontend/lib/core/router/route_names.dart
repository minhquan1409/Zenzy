class RouteNames {
  RouteNames._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String map = '/map';
  static const String feed = '/feed';
  static const String profile = '/profile';
  static const String privacy = '/privacy';
  static const String notifications = '/notifications';
  static const String notificationSettings = '/notifications/settings';

  static const String mapSearch = '/map/search';
  static const String nearby = '/nearby';
  // Events & Live Pins
  static const String events = '/events';
  static const String createEvent = '/events/create';
  static const String eventDetail = '/events/:id';
  static const String eventManageRequests = '/events/:id/requests';

  // Shops & Flash Deals
  static const String myShops = '/shops/me';
  static const String createShop = '/shops/create';
  static const String shopDetail = '/shops/:id';
  static const String createFlashDeal = '/shops/:id/deals/create';

  // Community Feed
  static const String createPost = '/posts/create';
  static const String postDetail = '/posts/:id';
  static const String savedPosts = '/me/saved-posts';

  // Profile & Friends
  static const String editProfile = '/profile/edit';
  static const String otherProfile = '/users/:id';
  static const String friends = '/friends';
  static const String addFriend = '/friends/add';
  static const String friendRequests = '/friends/requests';
  static const String blocklist= '/blocks';

  static const String chat = '/chat';
  static const String chatRoom = '/chat/:id';
}