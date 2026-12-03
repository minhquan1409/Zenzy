// Khớp 100% với phần Real-time (Socket.IO) trong openapi.yaml
class SocketEvents {
  SocketEvents._();

  static const String connectionReady = 'connection:ready';
  static const String connectionError = 'connection:error';
  static const String locationUpdate = 'location:update';
  static const String locationHide = 'location:hide';
  static const String eventCreated = 'event:created';
  static const String eventUpdated = 'event:updated';
  static const String chatMessage = 'chat:message';
  static const String notificationNew = 'notification:new';
}