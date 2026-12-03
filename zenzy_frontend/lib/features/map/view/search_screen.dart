import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/geo_utils.dart';
import '../viewmodel/map_view_model.dart';
import '../viewmodel/search_view_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchViewModel>().clear();
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchVm = context.watch<SearchViewModel>();
    final center = context.read<MapViewModel>().currentCenter;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Thanh tìm kiếm phía trên cùng
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFE5E7F0)),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        focusNode: _focusNode,
                        onChanged: (v) {
                          setState(() {});
                          searchVm.onQueryChanged(
                            v,
                            latitude: center.latitude,
                            longitude: center.longitude,
                          );
                        },
                        decoration: InputDecoration(
                          hintText: 'Search places, events, friends...',
                          hintStyle: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF8B7EE8),
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.textPrimary,
                            size: 22,
                          ),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: AppColors.textSecondary,
                                  ),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() {});
                                    searchVm.clear();
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Hàng 4 tab lọc: All | Shops | Events | People
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _FilterTab(
                      label: 'All',
                      selected: searchVm.filter == SearchCategoryFilter.all,
                      onTap: () =>
                          searchVm.setFilter(SearchCategoryFilter.all),
                    ),
                    const SizedBox(width: 4),
                    _FilterTab(
                      label: 'Shops',
                      selected: searchVm.filter == SearchCategoryFilter.shops,
                      onTap: () =>
                          searchVm.setFilter(SearchCategoryFilter.shops),
                    ),
                    const SizedBox(width: 4),
                    _FilterTab(
                      label: 'Events',
                      selected: searchVm.filter == SearchCategoryFilter.events,
                      onTap: () =>
                          searchVm.setFilter(SearchCategoryFilter.events),
                    ),
                    const SizedBox(width: 4),
                    _FilterTab(
                      label: 'People',
                      selected: searchVm.filter == SearchCategoryFilter.people,
                      onTap: () =>
                          searchVm.setFilter(SearchCategoryFilter.people),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Kết quả tìm kiếm
            Expanded(
              child: searchVm.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : searchVm.query.trim().isEmpty
                      ? const SizedBox.shrink()
                      : !searchVm.hasResults
                          ? Center(
                              child: Text(
                                'No results found for "${searchVm.query.trim()}"',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          : ListView(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              children: [
                                if (searchVm.shops.isNotEmpty) ...[
                                  const _SectionTitle('Shops'),
                                  ...searchVm.shops.map((shop) {
                                    final dist = GeoUtils.formatDistance(
                                      GeoUtils.distanceInMeters(
                                        center.latitude,
                                        center.longitude,
                                        shop.latitude,
                                        shop.longitude,
                                      ),
                                    );
                                    return _SearchResultCard(
                                      icon: Icons.storefront_rounded,
                                      iconBg: const Color(0xFFFFF1F2),
                                      iconColor: AppColors.primary,
                                      title: shop.name,
                                      subtitle: shop.address,
                                      trailing: dist,
                                      onTap: () => context.push(
                                        RouteNames.shopDetail
                                            .replaceFirst(':id', shop.id),
                                        extra: shop,
                                      ),
                                    );
                                  }),
                                  const SizedBox(height: 12),
                                ],
                                if (searchVm.events.isNotEmpty) ...[
                                  const _SectionTitle('Events'),
                                  ...searchVm.events.map((event) {
                                    final dist = GeoUtils.formatDistance(
                                      GeoUtils.distanceInMeters(
                                        center.latitude,
                                        center.longitude,
                                        event.latitude,
                                        event.longitude,
                                      ),
                                    );
                                    return _SearchResultCard(
                                      icon: Icons.event_available_rounded,
                                      iconBg: const Color(0xFFEDE9FE),
                                      iconColor: const Color(0xFF7C69EF),
                                      title: event.title,
                                      subtitle: event.placeName.isNotEmpty
                                          ? event.placeName
                                          : event.type,
                                      trailing: dist,
                                      onTap: () => context.push(
                                        RouteNames.eventDetail
                                            .replaceFirst(':id', event.id),
                                        extra: event,
                                      ),
                                    );
                                  }),
                                  const SizedBox(height: 12),
                                ],
                                if (searchVm.people.isNotEmpty) ...[
                                  const _SectionTitle('People'),
                                  ...searchVm.people.map(
                                    (user) => _SearchResultCard(
                                      icon: Icons.person_rounded,
                                      iconBg: const Color(0xFFEDE9FE),
                                      iconColor: const Color(0xFF7C69EF),
                                      avatarUrl: user.avatarUrl,
                                      fallbackInitial:
                                          user.displayName.isNotEmpty
                                              ? user.displayName[0]
                                                  .toUpperCase()
                                              : 'U',
                                      title: user.displayName,
                                      subtitle: '@${user.username}',
                                      onTap: () => context.push(
                                        RouteNames.otherProfile
                                            .replaceFirst(':id', user.id),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String? avatarUrl;
  final String? fallbackInitial;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback onTap;

  const _SearchResultCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.avatarUrl,
    this.fallbackInitial,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFECEEF2)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: iconBg,
                backgroundImage:
                    avatarUrl != null ? NetworkImage(avatarUrl!) : null,
                child: avatarUrl == null
                    ? (fallbackInitial != null
                        ? Text(
                            fallbackInitial!,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: iconColor,
                            ),
                          )
                        : Icon(icon, color: iconColor, size: 21))
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                Text(
                  trailing!,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7C69EF),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}