import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/upload_service.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../../map/viewmodel/map_view_model.dart';
import '../viewmodel/create_post_view_model.dart';
import '../viewmodel/feed_view_model.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _textCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  final List<File> _photos = [];
  bool _showInNearby = false;
  bool _isUploading = false;

  static const _borderColor = Color(0xFFE5E7F0);
  static const _hintColor = Color(0xFF9E8FD8);

  @override
  void dispose() {
    _textCtrl.dispose();
    _placeCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _textCtrl.text.trim().isNotEmpty || _photos.isNotEmpty;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _closeScreen([Object? result]) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(result);
    } else {
      context.go(RouteNames.feed);
    }
  }

  Future<void> _pickPhotos() async {
    if (_photos.length >= 4) return;
    final picked =
        await _picker.pickMultiImage(maxWidth: 1280, imageQuality: 85);
    if (picked.isNotEmpty && mounted) {
      setState(() {
        for (final x in picked) {
          if (_photos.length < 4) _photos.add(File(x.path));
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;

    setState(() => _isUploading = true);
    final List<String> uploadedUrls = [];

    try {
      final uploadService = context.read<UploadService>();
      for (final file in _photos) {
        final url = await uploadService.uploadImage(
          rawFile: file,
          purpose: 'POST_PHOTO',
        );
        if (url.isNotEmpty) uploadedUrls.add(url);
      }
    } catch (_) {
      // Vẫn đăng bài nếu có chữ dù upload ảnh lỗi
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }

    if (!mounted) return;
    final mapVm = context.read<MapViewModel>();
    final center = mapVm.currentCenter;
    final placeText = _placeCtrl.text.trim();

    final vm = context.read<CreatePostViewModel>();
    final created = await vm.submit(
      text: _textCtrl.text.trim(),
      photoUrls: uploadedUrls,
      placeName: placeText.isNotEmpty
          ? placeText
          : (_showInNearby ? mapVm.currentAreaName : null),
      latitude: _showInNearby ? center.latitude : null,
      longitude: _showInNearby ? center.longitude : null,
    );

    if (!mounted) return;
    if (created != null) {
      context.read<FeedViewModel>().prependPost(created);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post published!'),
          backgroundColor: AppColors.success,
        ),
      );
      _closeScreen(created);
    } else if (vm.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.errorMessage!),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;
    final isSubmitting =
        context.watch<CreatePostViewModel>().isSubmitting || _isUploading;
    final displayName = user?.displayName ?? 'Zenzy User';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: Colors.white,
          child: SafeArea(
            bottom: false,
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Color(0xFFF1F3F8), width: 1),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: _closeScreen,
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      'Create post',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _textCtrl,
                    builder: (context, value, _) {
                      final canSubmit =
                          value.text.trim().isNotEmpty || _photos.isNotEmpty;
                      return ElevatedButton(
                        onPressed:
                            (canSubmit && !isSubmitting) ? _submit : null,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(72, 36), // QUAN TRỌNG: Ghi đè cấu hình double.infinity của theme tổng
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          backgroundColor: canSubmit
                              ? AppColors.primary
                              : AppColors.primary.withValues(alpha: 0.4),
                          disabledBackgroundColor:
                              AppColors.primary.withValues(alpha: 0.4),
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Post',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. User Avatar + Name
            Row(
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: const Color(0xFFFFEAD8),
                  backgroundImage: user?.avatarUrl != null
                      ? NetworkImage(user!.avatarUrl!)
                      : null,
                  child: user?.avatarUrl == null
                      ? Text(
                          _initials(displayName),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFD97736),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2. Text Box
            TextField(
              controller: _textCtrl,
              maxLines: 5,
              maxLength: 500,
              buildCounter: (_,
                      {required currentLength,
                      required isFocused,
                      maxLength}) =>
                  null,
              decoration: InputDecoration(
                hintText: "What's happening around you?",
                hintStyle: const TextStyle(color: _hintColor, fontSize: 15.5),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: _borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Character Counter
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _textCtrl,
              builder: (_, value, __) => Text(
                '${value.text.length}/500',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 3. Photo Picker Tile (0/4) + Previews
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ..._photos.asMap().entries.map(
                      (e) => Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(
                              e.value,
                              width: 82,
                              height: 82,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _photos.removeAt(e.key)),
                              child: const CircleAvatar(
                                radius: 11,
                                backgroundColor: Colors.black54,
                                child: Icon(Icons.close,
                                    size: 13, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                if (_photos.length < 4)
                  GestureDetector(
                    onTap: _pickPhotos,
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _borderColor),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.camera_alt_outlined,
                            size: 21,
                            color: AppColors.textPrimary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_photos.length}/4',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // 4. Add a place (optional)
            TextField(
              controller: _placeCtrl,
              decoration: InputDecoration(
                hintText: 'Add a place (optional)',
                hintStyle: const TextStyle(color: _hintColor, fontSize: 15),
                prefixIcon: const Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFF7C69EF),
                  size: 20,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: _borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 5. Show in the Nearby feed Card + Switch
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _borderColor),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Show in the Nearby feed',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Attach your current area so people nearby see this post.',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Switch(
                    value: _showInNearby,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: const Color(0xFFE5E7F0),
                    trackOutlineColor:
                        WidgetStateProperty.all(Colors.transparent),
                    onChanged: (v) => setState(() => _showInNearby = v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}