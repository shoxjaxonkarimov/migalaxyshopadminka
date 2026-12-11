import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/dashboard_screen.dart';
import '../screens/prizes_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/winners_screen.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      // Login olib tashlangan — to‘g‘ridan-to‘g‘ri panel.
      if (state.matchedLocation == '/login' || state.matchedLocation == '/') {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/prizes',
        builder: (context, state) => const PrizesScreen(),
      ),
      GoRoute(
        path: '/winners',
        builder: (context, state) => const WinnersScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => const Scaffold(
      body: Center(child: Text('Sahifa topilmadi')),
    ),
  );
}
