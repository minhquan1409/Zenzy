import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../viewmodel/add_friend_view_model.dart';
import '../viewmodel/friends_view_model.dart';

class FriendsScreen extends StatefulWidget {
  final int initialTab;
  const FriendsScreen({super.key, this.initialTab = 0});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  late int _tabIndex; // 0: Friends, 1: Requests, 2: Add friends
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FriendsViewModel>().loadAll();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final friendsVm = context.watch<FriendsViewModel>();
    final addVm = context.watch<AddFriendViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Friends',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => context.push(RouteNames.blocklist),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDE9FE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.visibility_off_outlined,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F3F8), width: 1),
              ),
            ),
            child: Row(
              children: [
                _FriendTab(
                  label: 'Friends',
                  isSelected: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                const SizedBox(width: 24),
                _FriendTab(
                  label: 'Requests',
                  isSelected: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
                const SizedBox(width: 24),
                _FriendTab(
                  label: 'Add friends',
                  isSelected: _tabIndex == 2,
                  onTap: () => setState(() => _tabIndex = 2),
                ),
              ],
            ),
          ),
        ),
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          // TAB 0: FRIENDS
          friendsVm.friends.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEDE9FE),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.people_outline_rounded,
                            size: 34,
                            color: Color(0xFF7C69EF),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No friends yet',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Search people by username to send a friend request.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: 220,
                          height: 46,
                          child: ElevatedButton(
                            onPressed: () => setState(() => _tabIndex = 2),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Add friends',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: friendsVm.friends.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, idx) {
                    final f = friendsVm.friends[idx];
                    return ListTile(
                      onTap: () => context.push(RouteNames.otherProfile.replaceFirst(':id', f.id)),
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFEDE9FE),
                        child: Text(
                          f.displayName.isNotEmpty
                              ? f.displayName[0].toUpperCase()
                              : 'F',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF7C69EF),
                          ),
                        ),
                      ),
                      title: Text(f.displayName,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('@${f.username}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.person_remove_outlined),
                        onPressed: () => friendsVm.unfriend(f.id),
                      ),
                    );
                  },
                ),

          // TAB 1: REQUESTS
          friendsVm.requests.isEmpty
              ? const Center(
                  child: Text(
                    'No pending requests',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: friendsVm.requests.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, idx) {

                    final req = friendsVm.requests[idx];
                    final u = req.fromUser;
                    return ListTile(
                      onTap: () => context.push(RouteNames.otherProfile.replaceFirst(':id', u.id)),
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFEDE9FE),
                        child: Text(
                          u.displayName.isNotEmpty
                              ? u.displayName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF7C69EF),
                          ),
                        ),
                      ),
                      title: Text(u.displayName,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text('Friend request'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton(
                            onPressed: () =>
                                friendsVm.respondRequest(req.id, false),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(74, 36),
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton(
                            onPressed: () =>
                                friendsVm.respondRequest(req.id, true),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(76, 36),
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Accept'),
                          ),
                        ],
                      ),
                    );
                  },
                ),

          // TAB 2: ADD FRIENDS
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: addVm.search,
                  decoration: InputDecoration(
                    hintText: 'Search by username...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE5E7F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: addVm.isSearching
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.separated(
                          itemCount: addVm.results.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, idx) {
                            final u = addVm.results[idx];
                            final sent = u.friendshipStatus == 'REQUEST_SENT';
                            final isFriend = u.friendshipStatus == 'FRIENDS';
                            return ListTile(
                              onTap: () => context.push(RouteNames.otherProfile.replaceFirst(':id', u.id)),
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFEDE9FE),
                                child: Text(
                                  u.displayName.isNotEmpty
                                      ? u.displayName[0].toUpperCase()
                                      : 'U',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF7C69EF),
                                  ),
                                ),
                              ),
                              title: Text(u.displayName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              subtitle: Text('@${u.username}'),
                              trailing: ElevatedButton(
                                onPressed: (sent || isFriend)
                                    ? null
                                    : () async {
                                        final ok =
                                            await addVm.sendRequest(u.id);
                                        if (ok && context.mounted) {
                                          friendsVm.loadAll();
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(76, 36),
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  isFriend
                                      ? 'Friends'
                                      : (sent ? 'Sent' : 'Add'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                            );
                          },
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

class _FriendTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FriendTab({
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