import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_providers.dart';
import 'router/app_router.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

class MigalaxyAdminApp extends StatefulWidget {
  const MigalaxyAdminApp({super.key});

  @override
  State<MigalaxyAdminApp> createState() => _MigalaxyAdminAppState();
}

class _MigalaxyAdminAppState extends State<MigalaxyAdminApp> {
  late final AuthService _authService = AuthService();
  late final _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: _authService),
        ...buildAppProviders(),
      ],
      child: MaterialApp.router(
        title: 'MIGALAXYSHOP Admin',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        routerConfig: _router,
      ),
    );
  }
}
