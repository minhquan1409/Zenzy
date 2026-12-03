import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../viewmodel/notifications_view_model.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationsViewModel>().loadSettings();
    });
  }

  Future<void> _onChanged(String key, bool value) async {
    final ok =
        await context.read<NotificationsViewModel>().toggleSetting(key, value);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update notification settings'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationsViewModel>();
    final s = vm.settings;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Notification settings',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ),
      body: vm.isLoadingSettings
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFECEEF2)),
                  ),
                  child: Column(
                    children: [
                      _SettingSwitchTile(
                        title: 'Friend requests',
                        subtitle: 'When someone sends or accepts a request',
                        value: s.friendRequests,
                        onChanged: (v) => _onChanged('friend_requests', v),
                      ),
                      const Divider(height: 1),
                      _SettingSwitchTile(
                        title: 'Events & Live Pins',
                        subtitle: 'Join approvals and nearby event updates',
                        value: s.eventUpdates,
                        onChanged: (v) => _onChanged('event_updates', v),
                      ),
                      const Divider(height: 1),
                      _SettingSwitchTile(
                        title: 'Direct & Event messages',
                        subtitle: 'New chat messages from friends and groups',
                        value: s.chatMessages,
                        onChanged: (v) => _onChanged('chat_messages', v),
                      ),
                      const Divider(height: 1),
                      _SettingSwitchTile(
                        title: 'Community posts',
                        subtitle: 'Likes and comments on your posts',
                        value: s.postInteractions,
                        onChanged: (v) => _onChanged('post_interactions', v),
                      ),
                      const Divider(height: 1),
                      _SettingSwitchTile(
                        title: 'Flash deals',
                        subtitle: 'New flash deals from shops near you',
                        value: s.flashDeals,
                        onChanged: (v) => _onChanged('flash_deals', v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _SettingSwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingSwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      value: value,
      onChanged: onChanged,
      activeTrackColor: AppColors.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12.5,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}