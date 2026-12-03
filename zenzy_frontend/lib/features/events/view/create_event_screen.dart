import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../map/viewmodel/map_view_model.dart';
import '../viewmodel/create_event_view_model.dart';
import '../../../core/widgets/map_location_picker.dart';

class CreateEventScreen extends StatefulWidget {
  final bool initialIsLive;
  final LatLng? initialLocation;

  const CreateEventScreen({
    super.key,
    this.initialIsLive = true,
    this.initialLocation,
  });

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _placeController = TextEditingController();
  final _maxParticipantsController = TextEditingController();

  late bool _isLiveNow;
  String _selectedType = 'EVENT';
  int _liveDurationHours = 1;
  DateTime _scheduledStart = DateTime.now().add(const Duration(hours: 1));
  String _audience = 'EVERYONE';
  late LatLng _coords;

  static const _segmentBg = Color(0xFFF3F4F8);
  static const _borderColor = Color(0xFFE5E7F0);
  static const _hintColor = Color(0xFF9CA3AF);

  final List _types = const [
    {'id': 'EVENT', 'label': 'Event'},
    {'id': 'SPORTS', 'label': 'Sports'},
    {'id': 'STUDY', 'label': 'Study'},
    {'id': 'OTHER', 'label': 'Other'},
  ];

  final List<int> _durations = const [1, 2, 4, 8];

  @override
  void initState() {
    super.initState();
    _isLiveNow = widget.initialIsLive;
    final mapVm = context.read<MapViewModel>();
    _coords = widget.initialLocation ?? mapVm.currentCenter;
    _titleController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _placeController.dispose();
    _maxParticipantsController.dispose();
    super.dispose();
  }

  bool get _canSubmit => _titleController.text.trim().length >= 3;

  // Future<void> _pickLocationOnMap() async {
  //   final myLoc = context.read<MapViewModel>().currentCenter;
  //   final picked = await MapLocationPicker.show(
  //     context,
  //     initialCenter: _coords,
  //     myLocation: myLoc,
  //     title: 'Pin Event Location',
  //   );
  //   if (picked != null && mounted) {
  //     setState(() => _coords = picked);
  //   }
  // }

  Future<void> _pickLocationOnMap() async {
    final myLoc = context.read<MapViewModel>().currentCenter;
    final picked = await MapLocationPicker.show(
      context,
      initialCenter: _coords,
      myLocation: myLoc,
      title: 'Pin Event Location',
    );
    if (picked != null && mounted) {
      setState(() {
        _coords = picked.coords;
        if (picked.placeName != null && picked.placeName!.isNotEmpty) {
          _placeController.text = picked.placeName!;
        }
      });
    }
  }

  Future<void> _pickScheduledDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledStart,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledStart),
    );
    if (time == null || !mounted) return;

    setState(() {
      _scheduledStart = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

// Tìm hàm _submit() trong lib/features/events/view/create_event_screen.dart và thay bằng đoạn sau:

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập Title ít nhất 3 ký tự.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final mapVm = context.read<MapViewModel>();
    final effectiveStart = _isLiveNow ? DateTime.now() : _scheduledStart;
    final effectiveEnd = effectiveStart.add(Duration(hours: _liveDurationHours));
    final maxSpots = int.tryParse(_maxParticipantsController.text.trim());
    final placeName = _placeController.text.trim().isNotEmpty
        ? _placeController.text.trim()
        : mapVm.currentAreaName;

    final vm = context.read<CreateEventViewModel>();
    final created = await vm.submit(
      title: title,
      type: _selectedType,
      description: _descController.text.trim(),
      latitude: _coords.latitude,
      longitude: _coords.longitude,
      placeName: placeName,
      startTime: effectiveStart,
      endTime: effectiveEnd,
      isLive: _isLiveNow,
      maxParticipants: maxSpots,
      audience: _audience,
    );

    if (!mounted) return;
    if (created != null) {
      await mapVm.refreshNearby();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Posted to Map!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop(created);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.errorMessage ?? 'Không thể đăng sự kiện. Kiểm tra lại kết nối.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _hintColor, fontSize: 15),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
    final isSubmitting = context.watch<CreateEventViewModel>().isSubmitting;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        titleSpacing: 4,
        title: Text(
          _isLiveNow ? 'Create Live Pin' : 'Schedule Event',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Segmented Switch: Live now | Scheduled
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _segmentBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentButton(
                      label: 'Live now',
                      isSelected: _isLiveNow,
                      onTap: () => setState(() => _isLiveNow = true),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _SegmentButton(
                      label: 'Scheduled',
                      isSelected: !_isLiveNow,
                      onTap: () => setState(() => _isLiveNow = false),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Category Tabs: Event | Sports | Study | Other
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _segmentBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: _types.map((item) {
                  final id = item['id']!;
                  final selected = _selectedType == id;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _SegmentButton(
                        label: item['label']!,
                        isSelected: selected,
                        onTap: () => setState(() => _selectedType = id),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // 3. Title
            const _FieldLabel('Title'),
            TextField(
              controller: _titleController,
              decoration: _fieldDecoration('Give your pin a title'),
            ),
            const SizedBox(height: 18),

            // 4. Description
            const _FieldLabel('Description'),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration:
                  _fieldDecoration("What's happening? Who should come?"),
            ),
            const SizedBox(height: 18),

            // 5. Location (Coordinates + Change + Place name)
            const _FieldLabel('Location'),
            InkWell(
              onTap: _pickLocationOnMap,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _borderColor),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${_coords.latitude.toStringAsFixed(5)}, ${_coords.longitude.toStringAsFixed(5)}',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const Text(
                      'Change',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _placeController,
              decoration: _fieldDecoration('Place name (e.g. Riverside Courts)'),
            ),
            const SizedBox(height: 18),

            // 6. Start Time (nếu chọn Scheduled) & Live for / Duration
            if (!_isLiveNow) ...[
              const _FieldLabel('Starts at'),
              InkWell(
                onTap: _pickScheduledDateTime,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 18, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Text(
                        DateFormat('EEE, dd MMM · HH:mm')
                            .format(_scheduledStart),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],

            _FieldLabel(_isLiveNow ? 'Live for' : 'Duration'),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _segmentBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: _durations.map((hours) {
                  final selected = _liveDurationHours == hours;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _SegmentButton(
                        label: '$hours h',
                        isSelected: selected,
                        onTap: () =>
                            setState(() => _liveDurationHours = hours),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),

            // 7. Maximum participants
            const _FieldLabel('Maximum participants'),
            TextField(
              controller: _maxParticipantsController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _fieldDecoration('No limit'),
            ),
            const SizedBox(height: 18),

            // 8. Who can see it
            const _FieldLabel('Who can see it'),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _segmentBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentButton(
                      label: 'Everyone nearby',
                      isSelected: _audience == 'EVERYONE',
                      onTap: () => setState(() => _audience = 'EVERYONE'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _SegmentButton(
                      label: 'Close Friends',
                      isSelected: _audience == 'CLOSE_FRIENDS',
                      onTap: () => setState(() => _audience = 'CLOSE_FRIENDS'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),

            // 9. Post to Map button
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _canSubmit
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.45),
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
                        'Post to Map',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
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

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}