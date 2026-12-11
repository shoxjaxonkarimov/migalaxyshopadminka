import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dashboard_stats.dart';
import '../services/stats_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Dashboard',
      child: StreamBuilder<DashboardStats>(
        stream: context.read<StatsService>().watchStats(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorView(message: snapshot.error.toString());
          }
          if (!snapshot.hasData) {
            return const LoadingView();
          }
          final s = snapshot.data!;
          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxisCount = width >= 1200
                  ? 4
                  : width >= 800
                      ? 3
                      : width >= 520
                          ? 2
                          : 1;

              final cards = [
                StatCard(
                  label: 'Jami foydalanuvchilar',
                  value: '${s.totalUsers}',
                  icon: Icons.people_outline,
                ),
                StatCard(
                  label: 'Jami aylantirishlar',
                  value: '${s.totalSpins}',
                  icon: Icons.rotate_right,
                  accent: AppColors.gold,
                ),
                StatCard(
                  label: 'Jami g‘oliblar',
                  value: '${s.totalWinners}',
                  icon: Icons.emoji_events_outlined,
                  accent: AppColors.gold,
                ),
                StatCard(
                  label: 'Jami sovrinlar',
                  value: '${s.totalPrizes}',
                  icon: Icons.inventory_2_outlined,
                ),
                StatCard(
                  label: 'Qolgan sovrinlar',
                  value: '${s.remainingPrizes}',
                  icon: Icons.hourglass_bottom,
                  accent: AppColors.gold,
                ),
                StatCard(
                  label: 'Topshirilgan',
                  value: '${s.claimedPrizes}',
                  icon: Icons.check_circle_outline,
                  accent: AppColors.success,
                ),
                StatCard(
                  label: 'Kutilayotgan',
                  value: '${s.pendingPrizes}',
                  icon: Icons.pending_actions_outlined,
                  accent: AppColors.danger,
                ),
                StatCard(
                  label: 'Aksiya holati',
                  value: s.campaignActive ? 'FAOL' : 'TO‘XTAGAN',
                  icon: s.campaignActive
                      ? Icons.play_circle_outline
                      : Icons.pause_circle_outline,
                  accent:
                      s.campaignActive ? AppColors.success : AppColors.danger,
                ),
              ];

              return GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.35,
                ),
                itemCount: cards.length,
                itemBuilder: (_, i) => cards[i],
              );
            },
          );
        },
      ),
    );
  }
}
