import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/viewmodel/auth_view_model.dart';
import '../../services/socket_service.dart';
import '../model/conversation_model.dart';
import '../model/message_model.dart';
import '../viewmodel/chat_room_view_model.dart';
import '../viewmodel/conversations_view_model.dart';

class ChatRoomScreen extends StatefulWidget {
  final String conversationId;
  final ConversationModel? conversation;

  const ChatRoomScreen({
    super.key,
    required this.conversationId,
    this.conversation,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  StreamSubscription? _socketSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatRoomViewModel>().loadInitial(widget.conversationId);
      context
          .read<ConversationsViewModel>()
          .markReadLocalAndRemote(widget.conversationId);
      _bindSocket();
    });

    _scrollCtrl.addListener(() {
      if (_scrollCtrl.position.pixels >=
          _scrollCtrl.position.maxScrollExtent - 120) {
        context.read<ChatRoomViewModel>().loadMore(widget.conversationId);
      }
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
        if (msg.conversationId == widget.conversationId) {
          context.read<ChatRoomViewModel>().appendIncoming(msg);
          context.read<ConversationsViewModel>().onIncomingMessage(
                msg,
                isCurrentRoom: true,
              );
          context
              .read<ConversationsViewModel>()
              .markReadLocalAndRemote(widget.conversationId);
        }
      }
    });
  }

  @override
  void dispose() {
    _socketSub?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();

    final sent = await context
        .read<ChatRoomViewModel>()
        .send(widget.conversationId, text);
    if (sent != null && mounted) {
      context.read<ConversationsViewModel>().onIncomingMessage(
            sent,
            isCurrentRoom: true,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomVm = context.watch<ChatRoomViewModel>();
    final myUserId = context.read<AuthViewModel>().currentUser?.id ?? '';
    final title = widget.conversation?.displayTitle ?? 'Chat';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFEDE9FE),
              backgroundImage: widget.conversation?.displayAvatar != null
                  ? NetworkImage(widget.conversation!.displayAvatar!)
                  : null,
              child: widget.conversation?.displayAvatar == null
                  ? Icon(
                      widget.conversation?.type == 'EVENT'
                          ? Icons.event_available_rounded
                          : Icons.person_rounded,
                      size: 18,
                      color: const Color(0xFF7C69EF),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (widget.conversation?.otherUser != null)
                    Text(
                      '@${widget.conversation!.otherUser!.username}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    )
                  else if (widget.conversation != null)
                    Text(
                      '${widget.conversation!.memberCount} members',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (roomVm.isLoadingMore)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          Expanded(
            child: roomVm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : roomVm.messages.isEmpty
                    ? const Center(
                        child: Text(
                          'Say hi to start the conversation!',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        reverse: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        itemCount: roomVm.messages.length,
                        itemBuilder: (_, idx) {
                          final m = roomVm.messages[idx];
                          final isMine = m.senderId == myUserId;
                          return _MessageBubble(
                            message: m,
                            isMine: isMine,
                          );
                        },
                      ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              14,
              10,
              14,
              MediaQuery.of(context).padding.bottom + 10,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFECEEF2))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _handleSend(),
                    decoration: InputDecoration(
                      hintText: 'Write a message...',
                      filled: true,
                      fillColor: const Color(0xFFF4F5F9),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: roomVm.isSending ? null : _handleSend,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: roomVm.isSending
                          ? AppColors.primary.withValues(alpha: 0.6)
                          : AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMine;

  const _MessageBubble({required this.message, required this.isMine});

  @override
  Widget build(BuildContext context) {
    final timeStr =
        '${message.createdAt.hour.toString().padLeft(2, '0')}:${message.createdAt.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.72,
            ),
            decoration: BoxDecoration(
              color: isMine ? AppColors.primary : const Color(0xFFEAEAF8),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(22),
                topRight: const Radius.circular(22),
                bottomLeft: Radius.circular(isMine ? 22 : 6),
                bottomRight: Radius.circular(isMine ? 6 : 22),
              ),
            ),
            child: Text(
              message.content,
              style: TextStyle(
                fontSize: 15.5,
                height: 1.35,
                fontWeight: FontWeight.w400,
                color: isMine ? Colors.white : const Color(0xFF16162A),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              timeStr,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}