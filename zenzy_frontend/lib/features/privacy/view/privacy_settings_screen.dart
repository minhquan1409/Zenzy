import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../friends/viewmodel/friends_view_model.dart';
import '../viewmodel/privacy_view_model.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  int? _selectedDurationHours; // null = Until off, 1, 8, 24

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final privacyVm = context.read<PrivacyViewModel>();
      await privacyVm.loadSettings();
      if (!mounted) return;
      _inferDurationFromSettings(privacyVm.settings.shareUntil);
      context.read<FriendsViewModel>().loadAll();
    });
  }

  void _inferDurationFromSettings(DateTime? shareUntil) {
    if (shareUntil == null) {
      setState(() => _selectedDurationHours = null);
      return;
    }
    final remainingHours = shareUntil.difference(DateTime.now()).inHours;
    if (remainingHours <= 2) {
      setState(() => _selectedDurationHours = 1);
    } else if (remainingHours <= 12) {
      setState(() => _selectedDurationHours = 8);
    } else {
      setState(() => _selectedDurationHours = 24);
    }
  }

  Future<void> _openHiddenFromPicker() async {
    final privacyVm = context.read<PrivacyViewModel>();
    final friendsVm = context.read<FriendsViewModel>();
    if (friendsVm.friends.isEmpty) {
      await friendsVm.loadAll();
    }
    if (!mounted) return;

    final selectedIds = Set<String>.from(privacyVm.settings.hiddenFrom);

    final saved = await showModalBottomSheet<List<String>>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final friends = friendsVm.friends;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      'Hide location from',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Selected friends will not see you on the map.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (friends.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: Text(
                            'You have no friends in your list yet.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(ctx).size.height * 0.45,
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: friends.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (_, idx) {
                            final f = friends[idx];
                            final checked = selectedIds.contains(f.id);
                            return CheckboxListTile(
                              value: checked,
                              activeColor: const Color(0xFF7C69EF),
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                f.displayName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text('@${f.username}'),
                              onChanged: (val) {
                                setModalState(() {
                                  if (val == true) {
                                    selectedIds.add(f.id);
                                  } else {
                                    selectedIds.remove(f.id);
                                  }
                                });
                              },
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pop(ctx, selectedIds.toList()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (saved != null && mounted) {
      await privacyVm.updateHiddenFrom(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final privacyVm = context.watch<PrivacyViewModel>();
    final friendsVm = context.watch<FriendsViewModel>();
    final settings = privacyVm.settings;
    final isGhost = settings.ghostMode;
    final isSharing = settings.sharingEnabled && !isGhost;

    final hiddenNames = settings.hiddenFrom.map((id) {
      try {
        return friendsVm.friends.firstWhere((f) => f.id == id).displayName;
      } catch (_) {
        return 'Friend';
      }
    }).toList();

    final shareSubtitle = !isSharing
        ? 'Location sharing is paused'
        : (settings.shareUntil != null
            ? 'Until ${DateFormat('HH:mm, dd MMM').format(settings.shareUntil!.toLocal())}'
            : 'Until you turn it off');

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.pop(),
        ),
        titleSpacing: 4,
        title: const Text(
          'Location Privacy',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFECEEF2)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Banner tối màu trên cùng
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1B2E),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C69EF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your location. Your rules.',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Only your latest position is kept, for 15 minutes. No location history.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: Color(0xFFA5B4FC),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Thẻ Ghost Mode
            _PrivacySwitchCard(
              leading: const Icon(
                Icons.smart_toy_outlined,
                color: Color(0xFF7C69EF),
                size: 22,
              ),
              title: 'Ghost Mode',
              subtitle: '(Hide location completely)',
              value: isGhost,
              activeColor: const Color(0xFF7C69EF),
              onChanged: privacyVm.isLoading
                  ? null
                  : (val) => privacyVm.toggleGhostMode(val),
            ),
            const SizedBox(height: 14),

            // 3. Thẻ Share my location
            _PrivacySwitchCard(
              title: 'Share my location',
              subtitle: shareSubtitle,
              value: isSharing,
              activeColor: const Color(0xFF7C69EF),
              onChanged: privacyVm.isLoading
                  ? null
                  : (val) => privacyVm.toggleSharingEnabled(val),
            ),
            const SizedBox(height: 20),

            // 4. Who can see my location
            const Text(
              'Who can see my location',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Opacity(
              opacity: isGhost ? 0.5 : 1.0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFECEEF2)),
                ),
                child: Column(
                  children: [
                    _AudienceOptionTile(
                      icon: Icons.people_outline_rounded,
                      label: 'Friends Only',
                      selected: settings.audience == 'FRIENDS',
                      onTap: isGhost
                          ? null
                          : () => privacyVm.setAudience('FRIENDS'),
                    ),
                    const SizedBox(height: 4),
                    _AudienceOptionTile(
                      icon: Icons.lock_outline_rounded,
                      label: 'Close Friends',
                      selected: settings.audience == 'CLOSE_FRIENDS',
                      onTap: isGhost
                          ? null
                          : () => privacyVm.setAudience('CLOSE_FRIENDS'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 5. Share for (1 h | 8 h | 24 h | Until off)
            const Text(
              'Share for',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Opacity(
              opacity: isGhost ? 0.5 : 1.0,
              child: Row(
                children: [
                  _DurationPill(
                    label: '1 h',
                    selected: _selectedDurationHours == 1,
                    onTap: isGhost
                        ? null
                        : () {
                            setState(() => _selectedDurationHours = 1);
                            privacyVm.setShareDurationHours(1);
                          },
                  ),
                  const SizedBox(width: 8),
                  _DurationPill(
                    label: '8 h',
                    selected: _selectedDurationHours == 8,
                    onTap: isGhost
                        ? null
                        : () {
                            setState(() => _selectedDurationHours = 8);
                            privacyVm.setShareDurationHours(8);
                          },
                  ),
                  const SizedBox(width: 8),
                  _DurationPill(
                    label: '24 h',
                    selected: _selectedDurationHours == 24,
                    onTap: isGhost
                        ? null
                        : () {
                            setState(() => _selectedDurationHours = 24);
                            privacyVm.setShareDurationHours(24);
                          },
                  ),
                  const SizedBox(width: 8),
                  _DurationPill(
                    label: 'Until off',
                    selected: _selectedDurationHours == null,
                    onTap: isGhost
                        ? null
                        : () {
                            setState(() => _selectedDurationHours = null);
                            privacyVm.setShareDurationHours(null);
                          },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sharing stops automatically when the time is up.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 20),

            // 6. Hidden from + Edit list
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Hidden from',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                GestureDetector(
                  onTap: _openHiddenFromPicker,
                  child: const Text(
                    'Edit list',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'These friends won’t see your location.',
              style: TextStyle(
                fontSize: 13.5,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: _openHiddenFromPicker,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFECEEF2)),
                ),
                child: Text(
                  hiddenNames.isEmpty
                      ? 'Nobody — all chosen friends can see you.'
                      : hiddenNames.join(', '),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // 7. Precise location
            Opacity(
              opacity: isGhost ? 0.5 : 1.0,
              child: _PrivacySwitchCard(
                title: 'Precise location',
                subtitle: 'Share an exact spot when visible. Off: about 1 km.',
                value: settings.precise,
                activeColor: const Color(0xFF7C69EF),
                onChanged: (isGhost || privacyVm.isLoading)
                    ? null
                    : (val) => privacyVm.togglePrecise(val),
              ),
            ),
            const SizedBox(height: 14),

            // 8. Let others find me by search
            _PrivacySwitchCard(
              title: 'Let others find me by search',
              subtitle:
                  'Off: people find you only by typing your exact username.',
              value: settings.discoverable,
              activeColor: const Color(0xFF7C69EF),
              onChanged: privacyVm.isLoading
                  ? null
                  : (val) => privacyVm.toggleDiscoverable(val),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacySwitchCard extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String subtitle;
  final bool value;
  final Color activeColor;
  final ValueChanged<bool>? onChanged;

  const _PrivacySwitchCard({
    this.leading,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECEEF2)),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Switch(
            value: value,
            activeTrackColor: activeColor,
            activeThumbColor: Colors.white,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _AudienceOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _AudienceOptionTile({
    required this.icon,
    required this.label,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF3F1FE) : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: const Color(0xFF64748B),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_rounded,
                size: 20,
                color: Color(0xFF64748B),
              ),
          ],
        ),
      ),
    );
  }
}

class _DurationPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _DurationPill({
    required this.label,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : const Color(0xFFEAEAF8),
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}