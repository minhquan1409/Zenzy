
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../viewmodel/my_shop_view_model.dart';

class MyShopScreen extends StatefulWidget {
  const MyShopScreen({super.key});

  @override
  State<MyShopScreen> createState() => _MyShopScreenState();
}

class _MyShopScreenState extends State<MyShopScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MyShopViewModel>().loadMyShops();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyShopViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Shops',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business_outlined),
            onPressed: () async {
              await context.push(RouteNames.createShop);
              if (context.mounted) vm.loadMyShops();
            },
          ),
        ],
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.shops.isEmpty
              ? Center(
                  child: ElevatedButton.icon(
                    onPressed: () => context.push(RouteNames.createShop),
                    icon: const Icon(Icons.storefront_rounded),
                    label: const Text('Register Your First Shop'),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: vm.shops.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final s = vm.shops[idx];
                    return ListTile(
                      tileColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFFECEEF2)),
                      ),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFFFF1F2),
                        child: Icon(Icons.storefront_rounded,
                            color: AppColors.primary),
                      ),
                      title: Text(s.name,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${s.address} · ${s.status}'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(
                        RouteNames.shopDetail.replaceFirst(':id', s.id),
                        extra: s,
                      ),
                    );
                  },
                ),
    );
  }
}