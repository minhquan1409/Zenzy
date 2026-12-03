class NotificationSettingsModel {
  final bool friendRequests;
  final bool eventUpdates;
  final bool chatMessages;
  final bool postInteractions;
  final bool flashDeals;

  const NotificationSettingsModel({
    this.friendRequests = true,
    this.eventUpdates = true,
    this.chatMessages = true,
    this.postInteractions = true,
    this.flashDeals = true,
  });

  factory NotificationSettingsModel.fromJson(Map<String, dynamic> json) {
    return NotificationSettingsModel(
      friendRequests: json['friend_requests'] != false,
      eventUpdates: json['event_updates'] != false,
      chatMessages: json['chat_messages'] != false,
      postInteractions: json['post_interactions'] != false,
      flashDeals: (json['flash_deals'] ?? json['nearby_deals']) != false,
    );
  }

  NotificationSettingsModel copyWith({
    bool? friendRequests,
    bool? eventUpdates,
    bool? chatMessages,
    bool? postInteractions,
    bool? flashDeals,
  }) {
    return NotificationSettingsModel(
      friendRequests: friendRequests ?? this.friendRequests,
      eventUpdates: eventUpdates ?? this.eventUpdates,
      chatMessages: chatMessages ?? this.chatMessages,
      postInteractions: postInteractions ?? this.postInteractions,
      flashDeals: flashDeals ?? this.flashDeals,
    );
  }
}