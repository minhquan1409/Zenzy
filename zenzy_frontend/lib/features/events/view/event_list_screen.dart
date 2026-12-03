import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../map/viewmodel/map_view_model.dart';
import '../viewmodel/event_list_view_model.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final center = context.read<MapViewModel>().currentCenter;
      context.read<EventListViewModel>().loadNearby(
            center.latitude,
            center.longitude,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EventListViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      appBar: AppBar(title: const Text('Nearby Events')),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: vm.events.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final e = vm.events[idx];
                return ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFECEEF2)),
                  ),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(Icons.event_rounded, color: AppColors.primary),
                  ),
                  title: Text(e.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(e.placeName),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(
                    RouteNames.eventDetail.replaceFirst(':id', e.id),
                    extra: e,
                  ),
                );
              },
            ),
    );
  }
}