import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/di/providers.dart';
import 'services/connectivity_service.dart';
import 'services/local_database_service.dart';
import 'services/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo các dịch vụ lưu trữ cục bộ & theo dõi kết nối mạng
  final preferencesService = PreferencesService();
  await preferencesService.init();

  final localDatabaseService = LocalDatabaseService();
  await localDatabaseService.init();

  final connectivityService = ConnectivityService();
  await connectivityService.init();

  runApp(
    MultiProvider(
      providers: AppProviders.build(
        preferencesService: preferencesService,
        localDatabaseService: localDatabaseService,
        connectivityService: connectivityService,
      ),
      child: const ZenzyApp(),
    ),
  );
}