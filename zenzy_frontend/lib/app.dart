import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/viewmodel/auth_view_model.dart';

class ZenzyApp extends StatelessWidget {
  const ZenzyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm = context.read<AuthViewModel>();
    return MaterialApp.router(
      title: 'Zenzy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.getRouter(authVm),
    );
  }
}