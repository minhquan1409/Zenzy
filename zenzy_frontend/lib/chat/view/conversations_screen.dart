import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/router/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../features/friends/viewmodel/friends_view_model.dart';
import '../../services/socket_service.dart';
import '../model/conversation_model.dart';
import '../model/message_model.dart';
import '../viewmodel/conversations_view_model.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  StreamSubscription? _socketSub;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConversationsViewModel>().loadConversations();
      context.read<FriendsViewModel>().loadAll();
      _bindSocket();
    });
  }

  void _bindSocket() {
    final socketService = context.read<SocketService>();
    _socketSub?.cancel();
    _socketSub = socketService.onChatMessage.listen((data) {
      if (!mounted) return;
      final rawMsg = data['message'];
      if (rawMsg is Map) {
        final msg = MessageModel.fromJson(Map<String, dynamic>.from(rawMsg));
        context.read<ConversationsViewModel>().onIncomingMessage(msg);
      }
    });
  }

  @override
  void dispose() {
    _socketSub?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openNewChatSheet() {
    final friends = context.read<FriendsViewModel>().friends;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'New message',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: friends.isEmpty
                      ? const Center(
                          child: Text(
                            'Add friends first to start chatting.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : ListView.separated(
                          itemCount: friends.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, idx) {
                            final f = friends[idx];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFEDE9FE),
                                backgroundImage: f.avatarUrl != null
                                    ? NetworkImage(f.avatarUrl!)
                                    : null,
                                child: f.avatarUrl == null
                                    ? Text(
                                        f.displayName.isNotEmpty
                                            ? f.displayName[0].toUpperCase()
                                            : 'F',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF7C69EF),
                                        ),
                                      )
                                    : null,
                              ),
                              title: Text(
                                f.displayName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text('@${f.username}'),
                              onTap: () async {
                                Navigator.pop(ctx);
                                final conv = await context
                                    .read<ConversationsViewModel>()
                                    .startDirectChat(f.id);
                                if (conv != null && mounted) {
                                  context.push(
                                    RouteNames.chatRoom
                                        .replaceFirst(':id', conv.id),
                                    extra: conv,
                                  );
                                }
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (now.year == dt.year && now.month == dt.month && now.day == dt.day) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return '${dt.day}/${dt.month}';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ConversationsViewModel>();
    final items = _query.isEmpty
        ? vm.conversations
        : vm.conversations
            .where((c) =>
                c.displayTitle.toLowerCase().contains(_query.toLowerCase()))
            .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Messages',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _openNewChatSheet,
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDE9FE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.edit_square,
                  size: 20,
                  color: Color(0xFF7C69EF),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'Search conversations...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: const Color(0xFFF6F7FB),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChip(
                  label: 'All',
                  selected: vm.selectedFilter == null,
                  onTap: () => vm.loadConversations(),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Friends',
                  selected: vm.selectedFilter == 'DIRECT',
                  onTap: () => vm.loadConversations(type: 'DIRECT'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Events',
                  selected: vm.selectedFilter == 'EVENT',
                  onTap: () => vm.loadConversations(type: 'EVENT'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () =>
                        vm.loadConversations(type: vm.selectedFilter),
                    child: items.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 140),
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
                                        Icons.chat_bubble_outline_rounded,
                                        size: 32,
                                        color: Color(0xFF7C69EF),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    const Text(
                                      'No messages yet',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Tap the top-right icon to message a friend.',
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
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1, indent: 68),
                            itemBuilder: (_, idx) {
                              final c = items[idx];
                              return _ConversationTile(
                                conversation: c,
                                timeLabel: _formatTime(
                                  c.lastMessage?.createdAt ?? c.updatedAt,
                                ),
                                onTap: () {
                                  vm.markReadLocalAndRemote(c.id);
                                  context.push(
                                    RouteNames.chatRoom
                                        .replaceFirst(':id', c.id),
                                    extra: c,
                                  );
                                },
                                onLongPress: () => _showOptions(c),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showOptions(ConversationModel c) {
    final vm = context.read<ConversationsViewModel>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                c.muted
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
              ),
              title: Text(
                c.muted ? 'Unmute notifications' : 'Mute notifications',
              ),
              onTap: () {
                Navigator.pop(ctx);
                vm.toggleMute(c.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text(
                'Delete conversation',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () {
                Navigator.pop(ctx);
                vm.hideConversation(c.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.textPrimary : const Color(0xFFF3F4F8),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final ConversationModel conversation;
  final String timeLabel;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ConversationTile({
    required this.conversation,
    required this.timeLabel,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    final hasUnread = c.unreadCount > 0;

    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      contentPadding: const EdgeInsets.symmetric(vertical: 6),
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: const Color(0xFFEDE9FE),
        backgroundImage:
            c.displayAvatar != null ? NetworkImage(c.displayAvatar!) : null,
        child: c.displayAvatar == null
            ? Icon(
                c.type == 'EVENT'
                    ? Icons.event_available_rounded
                    : Icons.person_rounded,
                color: const Color(0xFF7C69EF),
              )
            : null,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              c.displayTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: hasUnread ? FontWeight.w800 : FontWeight.w700,
              ),
            ),
          ),
          if (c.muted)
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: Icon(Icons.volume_off, size: 15, color: Colors.grey),
            ),
          Text(
            timeLabel,
            style: TextStyle(
              fontSize: 12,
              color: hasUnread ? AppColors.primary : AppColors.textSecondary,
              fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Row(
          children: [
            Expanded(
              child: Text(
                c.lastMessage?.content ?? 'Start a conversation',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  color: hasUnread
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (hasUnread)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${c.unreadCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}