class ApiEndpoints {
  ApiEndpoints._(); // Ngăn khởi tạo instance

  // =========================================================================
  // 1. BASE URLS & SOCKET (Từ mục servers trong openapi.yaml)
  // =========================================================================
  static const String prodBaseUrl = 'https://zenzy.dpdns.org/v1';
  static const String localBaseUrl = 'http://localhost:3100/v1';
  
  // Socket.IO kết nối vào host gốc (không có tiền tố /v1)
  static const String prodSocketUrl = 'https://zenzy.dpdns.org';
  static const String localSocketUrl = 'http://localhost:3100';

  // Đã cấu hình trỏ thẳng lên server AWS đã deploy
  static const String baseUrl = prodBaseUrl;
  static const String socketUrl = prodSocketUrl;

  // =========================================================================
  // 2. HEALTH CHECK (Không dùng tiền tố /v1)
  // =========================================================================
  static const String health = '/health';

  // =========================================================================
  // 3. AUTHENTICATION (UC-01)
  // =========================================================================
  static const String register = '/auth/register';
  static const String registerVerify = '/auth/register/verify';
  static const String registerResend = '/auth/register/resend';
  static const String login = '/auth/login';
  static const String googleSignIn = '/auth/google';
  static const String forgotPassword = '/auth/password/forgot';
  static const String resetPassword = '/auth/password/reset';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';

  // =========================================================================
  // 4. ACCOUNT & USERS (UC-02, UC-05, NFR-10, NFR-20)
  // =========================================================================
  static const String me = '/me';
  static const String changePassword = '/me/password';
  static const String guardianConsent = '/me/guardian-consent';
  
  static const String users = '/users';
  static const String usersSearch = '/users';
  static String userById(String userId) => '/users/$userId';
  static String userProfile(String userId) => '/users/$userId';

  // =========================================================================
  // 5. LOCATION, PRIVACY & MAP (UC-03, UC-04, UC-07, UC-23)
  // =========================================================================
  static const String privacy = '/me/privacy';
  static const String updateLocation = '/me/location';
  static const String mapNearby = '/map/nearby';
  static const String search = '/search';

  // =========================================================================
  // 6. FRIENDS & BLOCKING (UC-05)
  // =========================================================================
  static const String friends = '/friends';
  static const String friendRequests = '/friends/requests';
  static String friendRequestById(String requestId) => '/friends/requests/$requestId';
  static String respondFriendRequest(String requestId) => '/friends/requests/$requestId';
  static String unfriendOrWithdraw(String userId) => '/friends/$userId';
  static String removeFriend(String friendId) => '/friends/$friendId';
  static String closeFriend(String userId) => '/friends/$userId/close';

  static const String blocks = '/blocks';
  static String unblockUser(String userId) => '/blocks/$userId';

  // =========================================================================
  // 7. EVENTS & LIVE PINS (UC-08 -> UC-11)
  // =========================================================================
  static const String myEvents = '/me/events';
  static const String events = '/events';
  static String eventDetail(String eventId) => '/events/$eventId';
  static String cancelEvent(String eventId) => '/events/$eventId/cancel';
  static String eventParticipants(String eventId) => '/events/$eventId/participants';
  static String eventRequests(String eventId) => '/events/$eventId/requests';
  static String cancelOrLeaveEvent(String eventId) => '/events/$eventId/requests/me';
  static String eventRequestAction(String eventId, String requestId) => '/events/$eventId/requests/$requestId';
  
  // Xin tham gia, hủy yêu cầu / rời sự kiện, duyệt yêu cầu, kích thành viên
  static String eventRequestById(String eventId, String requestId) => '/events/$eventId/requests/$requestId';
  static String removeEventMember(String eventId, String userId) => '/events/$eventId/members/$userId';

  // =========================================================================
  // 8. SHOPS & FLASH DEALS (UC-12 -> UC-15)
  // =========================================================================
  static const String shops = '/shops';
  static const String myShops = '/me/shops';
  static String shopDetail(String shopId) => '/shops/$shopId';
  static String shopDeals(String shopId) => '/shops/$shopId/deals';
  static String shopDealAction(String shopId, String dealId) => '/shops/$shopId/deals/$dealId';

  // =========================================================================
  // 9. COMMUNITY FEED (UC-21)
  // =========================================================================
  static const String posts = '/posts';
  static const String savedPosts = '/me/saved-posts';
  static String postDetail(String postId) => '/posts/$postId';
  static String postLike(String postId) => '/posts/$postId/like';
  static String postSave(String postId) => '/posts/$postId/save';
  static String postComments(String postId) => '/posts/$postId/comments';

  // =========================================================================
  // 10. UPLOADS (UC-02, UC-14, UC-21)
  // =========================================================================
  static const String signUpload = '/uploads/sign';
  static const String localUpload = '/uploads/local'; // Chỉ dùng khi dev local không có S3

  // =========================================================================
  // 11. CHAT & CONVERSATIONS (UC-06)
  // =========================================================================
  static const String conversations = '/conversations';
  static String conversationById(String id) => '/conversations/$id';
  static String conversationMessages(String id) => '/conversations/$id/messages';
  static String markConversationRead(String id) => '/conversations/$id/read';

  // =========================================================================
  // 12. NOTIFICATIONS & DEVICE TOKENS (UC-22)
  // =========================================================================
  static const String notifications = '/notifications';
  static const String readAllNotifications = '/notifications/read-all';
  static String notificationById(String id) => '/notifications/$id';
  static const String notificationSettings = '/me/notification-settings';
  static const String deviceTokens = '/me/device-tokens';

  // =========================================================================
  // 13. REPORTS & MODERATION (UC-16)
  // =========================================================================
  static const String reports = '/reports';

  // =========================================================================
  // 14. SYSTEM ADMIN (UC-17 -> UC-20 - Dành cho Web Dashboard)
  // =========================================================================
  static const String adminReports = '/admin/reports';
  static String adminReportById(String reportId) => '/admin/reports/$reportId';
  static const String adminShops = '/admin/shops';
  static String adminShopById(String shopId) => '/admin/shops/$shopId';
  static const String adminUsers = '/admin/users';
  static String adminUserStatus(String userId) => '/admin/users/$userId/status';
}