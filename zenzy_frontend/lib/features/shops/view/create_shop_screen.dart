import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/upload_service.dart';
import '../../map/viewmodel/map_view_model.dart';
import '../model/menu_item_model.dart';
import '../viewmodel/create_shop_view_model.dart';

class CreateShopScreen extends StatefulWidget {
  const CreateShopScreen({super.key});

  @override
  State<CreateShopScreen> createState() => _CreateShopScreenState();
}

class _MenuDraftRow {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();
  File? photoFile;
  String? uploadedPhotoUrl;

  void dispose() {
    nameCtrl.dispose();
    priceCtrl.dispose();
  }
}

class _CreateShopScreenState extends State<CreateShopScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  File? _coverFile;
  bool _isUploadingMedia = false;

  late LatLng _coords;
  final List<_MenuDraftRow> _menuRows = [_MenuDraftRow()];

  static const _borderColor = Color(0xFFE5E7F0);
  static const _placeholderFill = Color(0xFFE8E8F3);
  static const _hintColor = Color(0xFF9E8FD8);

  @override
  void initState() {
    super.initState();
    final mapVm = context.read<MapViewModel>();
    _coords = mapVm.currentCenter;
    _nameCtrl.addListener(() => setState(() {}));
    _addressCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    _hoursCtrl.dispose();
    for (final row in _menuRows) {
      row.dispose();
    }
    super.dispose();
  }

  bool get _canSubmit =>
      _nameCtrl.text.trim().length >= 2 &&
      _addressCtrl.text.trim().length >= 3;

  Future<void> _pickCoverPhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 85,
    );
    if (picked != null && mounted) {
      setState(() => _coverFile = File(picked.path));
    }
  }

  Future<void> _pickMenuPhoto(int index) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (picked != null && mounted) {
      setState(() => _menuRows[index].photoFile = File(picked.path));
    }
  }

  void _addMenuRow() {
    setState(() {
      _menuRows.add(_MenuDraftRow());
    });
  }

  void _removeMenuRow(int index) {
    if (_menuRows.length == 1) {
      setState(() {
        _menuRows[0].nameCtrl.clear();
        _menuRows[0].priceCtrl.clear();
        _menuRows[0].photoFile = null;
        _menuRows[0].uploadedPhotoUrl = null;
      });
      return;
    }
    setState(() {
      final removed = _menuRows.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _editCoordinatesDialog() async {
    final latCtrl =
        TextEditingController(text: _coords.latitude.toStringAsFixed(5));
    final lngCtrl =
        TextEditingController(text: _coords.longitude.toStringAsFixed(5));

    final updated = await showDialog<LatLng>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Location on the map'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: latCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'Latitude'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: lngCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'Longitude'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final lat = double.tryParse(latCtrl.text.trim());
              final lng = double.tryParse(lngCtrl.text.trim());
              if (lat != null && lng != null) {
                Navigator.pop(ctx, LatLng(lat, lng));
              }
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );

    if (updated != null && mounted) {
      setState(() => _coords = updated);
    }
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final address = _addressCtrl.text.trim();
    if (name.length < 2 || address.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid shop name and address.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isUploadingMedia = true);
    String? coverUrl;
    final List<MenuItemModel> menuPayload = [];

    try {
      final uploadService = context.read<UploadService>();

      // 1. Upload ảnh bìa nếu có chọn
      if (_coverFile != null) {
        coverUrl = await uploadService.uploadImage(
          rawFile: _coverFile!,
          purpose: 'SHOP_IMAGE',
        );
      }

      // 2. Upload ảnh từng món & gom danh sách menu
      for (final row in _menuRows) {
        final itemName = row.nameCtrl.text.trim();
        final itemPrice = double.tryParse(row.priceCtrl.text.trim());
        if (itemName.isEmpty || itemPrice == null || itemPrice < 0) continue;

        String? itemPhotoUrl = row.uploadedPhotoUrl;
        if (row.photoFile != null && itemPhotoUrl == null) {
          itemPhotoUrl = await uploadService.uploadImage(
            rawFile: row.photoFile!,
            purpose: 'SHOP_IMAGE',
          );
        }
        menuPayload.add(
          MenuItemModel(
            name: itemName,
            price: itemPrice,
            photoUrl: itemPhotoUrl,
          ),
        );
      }
    } catch (_) {
      // Nếu lỗi upload ảnh tạm thời vẫn cho phép gửi thông tin quán
    } finally {
      if (mounted) setState(() => _isUploadingMedia = false);
    }

    if (!mounted) return;
    final vm = context.read<CreateShopViewModel>();
    final created = await vm.submit(
      name: name,
      address: address,
      latitude: _coords.latitude,
      longitude: _coords.longitude,
      description: _descCtrl.text.trim(),
      hours: _hoursCtrl.text.trim(),
      coverUrl: coverUrl,
      menu: menuPayload,
    );

    if (!mounted) return;
    if (created != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Shop submitted! It will appear once approved.'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop(created);
    } else if (vm.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.errorMessage!),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  InputDecoration _fieldDecoration(String hint, {Widget? prefixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _hintColor, fontSize: 15),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        context.watch<CreateShopViewModel>().isSubmitting || _isUploadingMedia;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFF1F3F8)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        titleSpacing: 4,
        title: const Text(
          'Create shop',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Info Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _borderColor),
              ),
              child: const Text(
                'Your shop will be visible on Zenzy after an admin approves it.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Add Cover Photo Box
            GestureDetector(
              onTap: _pickCoverPhoto,
              child: Container(
                height: 165,
                decoration: BoxDecoration(
                  color: _placeholderFill,
                  borderRadius: BorderRadius.circular(20),
                  image: _coverFile != null
                      ? DecorationImage(
                          image: FileImage(_coverFile!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.camera_alt_outlined,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _coverFile == null
                            ? 'Add cover photo'
                            : 'Change cover photo',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 3. Shop name
            const _FieldLabel('Shop name'),
            TextField(
              controller: _nameCtrl,
              decoration: _fieldDecoration('Shop name'),
            ),
            const SizedBox(height: 18),

            // 4. Description
            const _FieldLabel('Description'),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: _fieldDecoration('What makes your place special?'),
            ),
            const SizedBox(height: 18),

            // 5. Address
            const _FieldLabel('Address'),
            TextField(
              controller: _addressCtrl,
              decoration: _fieldDecoration('Street, ward, district'),
            ),
            const SizedBox(height: 14),

            // 6. Location on the map + Change
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _borderColor),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 20,
                    color: Color(0xFF4B5563),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Location on the map',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _editCoordinatesDialog,
                    child: const Text(
                      'Change',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 7. Opening hours
            const _FieldLabel('Opening hours'),
            TextField(
              controller: _hoursCtrl,
              decoration: _fieldDecoration(
                'e.g. 07:00 – 22:00',
                prefixIcon: const Icon(
                  Icons.access_time_rounded,
                  size: 20,
                  color: Color(0xFF4B5563),
                ),
              ),
            ),
            const SizedBox(height: 22),

            // 8. Menu Header + Add item
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Menu',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                GestureDetector(
                  onTap: _addMenuRow,
                  child: const Text(
                    'Add item',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Danh sách các dòng Menu
            ..._menuRows.asMap().entries.map((entry) {
              final idx = entry.key;
              final row = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    // Ô vuông chọn ảnh món
                    GestureDetector(
                      onTap: () => _pickMenuPhoto(idx),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _placeholderFill,
                          borderRadius: BorderRadius.circular(14),
                          image: row.photoFile != null
                              ? DecorationImage(
                                  image: FileImage(row.photoFile!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: row.photoFile == null
                            ? const Icon(
                                Icons.camera_alt_outlined,
                                size: 20,
                                color: AppColors.textPrimary,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Item name
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: row.nameCtrl,
                        decoration: _fieldDecoration('Item name'),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Price
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: row.priceCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        decoration: _fieldDecoration('Price'),
                      ),
                    ),
                    const SizedBox(width: 4),

                    // Nút xóa dòng
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _removeMenuRow(idx),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 21,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: _canSubmit
                    ? AppColors.primary
                    : AppColors.primary.withValues(alpha: 0.42),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Submit for review',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}