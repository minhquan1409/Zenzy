import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../friends/model/friend_model.dart';

class BlocklistScreen extends StatefulWidget {
  const BlocklistScreen({super.key});

  @override
  State<BlocklistScreen> createState() => _BlocklistScreenState();
}

class _BlocklistScreenState extends State<BlocklistScreen> {
  bool _isLoading = true;
  List<FriendModel> _blockedUsers = [];

  @override
  void initState() {
    super.initState();
    _loadBlockedUsers();
  }

  Future<void> _loadBlockedUsers() async {
    setState(() => _isLoading = true);
    try {
      final apiClient = context.read<ApiClient>();
      final response = await apiClient.dio.get<dynamic>(ApiEndpoints.blocks);
      final raw = response.data;

      List<dynamic> list = [];
      if (raw is Map) {
        if (raw['items'] is List) {
          list = raw['items'] as List;
        } else if (raw['data'] is List) {
          list = raw['data'] as List;
        } else if (raw['data'] is Map && raw['data']['items'] is List) {
          list = raw['data']['items'] as List;
        }
      } else if (raw is List) {
        list = raw;
      }

      // FriendModel.fromJson tự động bóc tách key 'user' bên trong mỗi phần tử
      final parsed = list
          .whereType()
          .map((e) => FriendModel.fromJson(e))
          .where((u) => u.id.isNotEmpty)
          .toList();

      if (mounted) {
        setState(() => _blockedUsers = parsed);
      }
    } catch (e) {
      debugPrint('GET /blocks ERROR: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _unblockUser(FriendModel user) async {
    final apiClient = context.read<ApiClient>();
    try {
      await apiClient.dio.delete(ApiEndpoints.unblockUser(user.id));
      if (mounted) {
        setState(() {
          _blockedUsers.removeWhere((u) => u.id == user.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unblocked ${user.displayName}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not unblock user. Please try again.'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Blocked users',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadBlockedUsers,
              child: _blockedUsers.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 180),
                        Center(
                          child: Text(
                            'No blocked users',
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _blockedUsers.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, idx) {
                        final u = _blockedUsers[idx];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFEDE9FE),
                            backgroundImage: u.avatarUrl != null
                                ? NetworkImage(u.avatarUrl!)
                                : null,
                            child: u.avatarUrl == null
                                ? Text(
                                    u.displayName.isNotEmpty
                                        ? u.displayName[0].toUpperCase()
                                        : 'U',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF7C69EF),
                                    ),
                                  )
                                : null,
                          ),
                          title: Text(
                            u.displayName,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text('@${u.username}'),
                          trailing: OutlinedButton(
                            onPressed: () => _unblockUser(u),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(84, 36),
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Unblock',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}