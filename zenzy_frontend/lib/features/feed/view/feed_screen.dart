import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../map/viewmodel/map_view_model.dart';
import '../model/post_model.dart';
import '../viewmodel/feed_view_model.dart';
import '../../notifications/viewmodel/notifications_view_model.dart';
import '../../report/view/report_sheet.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final center = context.read<MapViewModel>().currentCenter;
      context.read<FeedViewModel>().loadFeed(
            latitude: center.latitude,
            longitude: center.longitude,
          );
    });
    _scrollCtrl.addListener(() {
      if (_scrollCtrl.position.pixels >=
          _scrollCtrl.position.maxScrollExtent - 250) {
        context.read<FeedViewModel>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _switchFeed(String feedType) {
    final center = context.read<MapViewModel>().currentCenter;
    context.read<FeedViewModel>().loadFeed(
          feed: feedType,
          latitude: center.latitude,
          longitude: center.longitude,
        );
  }

  void _showPostOptions(BuildContext context, PostModel post) {
    final feedVm = context.read<FeedViewModel>();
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
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                if (post.isMine) ...[
                  _SheetActionRow(
                    icon: Icons.edit_outlined,
                    iconBg: const Color(0xFFEDE9FE),
                    iconColor: const Color(0xFF7C3AED),
                    label: 'Edit post',
                    onTap: () {
                      Navigator.pop(ctx);
                      _showEditPostDialog(context, feedVm, post);
                    },
                  ),
                  const SizedBox(height: 14),
                  _SheetActionRow(
                    icon: Icons.delete_outline_rounded,
                    iconBg: const Color(0xFFFFF1F2),
                    iconColor: AppColors.primary,
                    label: 'Delete post',
                    labelColor: AppColors.primary,
                    onTap: () async {
                      Navigator.pop(ctx);
                      await feedVm.deletePost(post.id);
                    },
                  ),
                ] else ...[
                  _SheetActionRow(
                    icon: Icons.report_gmailerrorred_rounded,
                    iconBg: const Color(0xFFFFF1F2),
                    iconColor: AppColors.primary,
                    label: 'Report post',
                    labelColor: AppColors.primary,
                    onTap: () {
                      Navigator.pop(ctx);
                      ReportSheet.show(
                        context,
                        targetType: 'POST',
                        targetId: post.id,
                        targetName: post.text.trim().isNotEmpty
                            ? post.text.trim()
                            : 'Post by ${post.author.displayName}',
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  _SheetActionRow(
                    icon: Icons.person_outline_rounded,
                    iconBg: const Color(0xFFEDE9FE),
                    iconColor: const Color(0xFF7C3AED),
                    label: 'View profile',
                    onTap: () {
                      context.push(
                        RouteNames.otherProfile.replaceFirst(':id', post.author.id),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showEditPostDialog(
    BuildContext context,
    FeedViewModel feedVm,
    PostModel post,
  ) async {
    final editCtrl = TextEditingController(text: post.text);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit post'),
        content: TextField(
          controller: editCtrl,
          maxLines: 4,
          maxLength: 500,
          decoration: const InputDecoration(hintText: 'Update your post...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, editCtrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != null && saved.isNotEmpty) {
      await feedVm.editPost(post.id, saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FeedViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'zenzy',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        actions: [
          // Nút cây bút tròn tím nhạt mở Create Post
          GestureDetector(
            onTap: () => context.push(RouteNames.createPost),
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFEDE9FE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.edit_outlined,
                size: 19,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Nút chuông thông báo kèm chấm đỏ
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Consumer<NotificationsViewModel>(
              builder: (context, notifVm, _) {
                return GestureDetector(
                  onTap: () => context.push(RouteNames.notifications),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF3F4F6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          size: 21,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (notifVm.unreadCount > 0)
                        Positioned(
                          top: 3,
                          right: 3,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F3F8), width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                _UnderlineFeedTab(
                  label: 'For You',
                  isSelected: vm.selectedFeed == 'FOR_YOU',
                  onTap: () => _switchFeed('FOR_YOU'),
                ),
                const SizedBox(width: 24),
                _UnderlineFeedTab(
                  label: 'Friends',
                  isSelected: vm.selectedFeed == 'FOLLOWING',
                  onTap: () => _switchFeed('FOLLOWING'),
                ),
                const SizedBox(width: 24),
                _UnderlineFeedTab(
                  label: 'Nearby',
                  isSelected: vm.selectedFeed == 'NEARBY',
                  onTap: () => _switchFeed('NEARBY'),
                ),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _switchFeed(vm.selectedFeed),
        child: vm.isLoading
            ? const Center(child: CircularProgressIndicator())
            : vm.posts.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 140),
                      Center(
                        child: Text(
                          'No posts yet. Share what is happening nearby!',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    itemCount: vm.posts.length + (vm.isLoadingMore ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, idx) {
                      if (idx >= vm.posts.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final post = vm.posts[idx];
                      return _PostCard(
                        post: post,
                        onLike: () => vm.toggleLike(post),
                        onSave: () => vm.toggleSave(post),
                        onMore: () => _showPostOptions(context, post),
                        onOpenDetail: () => context.push(
                          RouteNames.postDetail.replaceFirst(':id', post.id),
                          extra: post,
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class _UnderlineFeedTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _UnderlineFeedTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? AppColors.textPrimary
                    : const Color(0xFF7C69EF),
              ),
            ),
          ),
          Container(
            height: 3,
            width: 26,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onMore;
  final VoidCallback onOpenDetail;

  const _PostCard({
    required this.post,
    required this.onLike,
    required this.onSave,
    required this.onMore,
    required this.onOpenDetail,
  });

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('dd MMM').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = _relativeTime(post.createdAt);
    final hasPlace = post.placeName != null && post.placeName!.isNotEmpty;

    return GestureDetector(
      onTap: onOpenDetail,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFECEEF2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header bài viết
            Row(
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: post.isMine
                      ? const Color(0xFFFFEAD8)
                      : const Color(0xFFEDE9FE),
                  backgroundImage: post.author.avatarUrl != null
                      ? NetworkImage(post.author.avatarUrl!)
                      : null,
                  child: post.author.avatarUrl == null
                      ? Text(
                          _initials(post.author.displayName),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: post.isMine
                                ? const Color(0xFFD97736)
                                : const Color(0xFF7C3AED),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.author.displayName,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF7C69EF),
                          ),
                          children: [
                            TextSpan(text: timeStr),
                            if (hasPlace) ...[
                              const TextSpan(text: '  •  '),
                              TextSpan(
                                text: post.placeName!,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onMore,
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    color: Color(0xFF7C69EF),
                  ),
                ),
              ],
            ),

            // Nội dung bài viết
            if (post.text.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                post.text,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: AppColors.textPrimary,
                ),
              ),
            ],

            // Ảnh đính kèm (nếu có)
            if (post.photoUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  post.photoUrls.first,
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Thanh tương tác (Tim, Bình luận, Bookmark)
            Row(
              children: [
                InkWell(
                  onTap: onLike,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(
                          post.likedByMe
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 20,
                          color: post.likedByMe
                              ? AppColors.primary
                              : const Color(0xFF7C69EF),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${post.likeCount}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7C69EF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Row(
                  children: [
                    const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 19,
                      color: Color(0xFF7C69EF),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${post.commentCount}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF7C69EF),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onSave,
                  icon: Icon(
                    post.savedByMe
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 21,
                    color: post.savedByMe
                        ? AppColors.primary
                        : const Color(0xFF7C69EF),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetActionRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final Color labelColor;
  final VoidCallback onTap;

  const _SheetActionRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    this.labelColor = AppColors.textPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}