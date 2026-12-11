import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/winner.dart';
import '../services/winner_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

class WinnersScreen extends StatelessWidget {
  const WinnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd.MM.yyyy HH:mm');

    return AppScaffold(
      title: 'G‘oliblar',
      child: StreamBuilder<List<Winner>>(
        stream: context.read<WinnerService>().watchWinners(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorView(message: snapshot.error.toString());
          }
          if (!snapshot.hasData) return const LoadingView();

          final winners = snapshot.data!;
          if (winners.isEmpty) {
            return const Center(
              child: Text(
                'Hali g‘oliblar yo‘q',
                style: TextStyle(color: AppColors.muted),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: winners.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final w = winners[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w.userName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Telegram: ${w.telegramId.isEmpty ? '—' : w.telegramId}',
                            style: const TextStyle(color: AppColors.muted),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Sovrin: ${w.prizeName}',
                            style: const TextStyle(color: AppColors.gold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Sana: ${w.wonAt == null ? '—' : dateFmt.format(w.wonAt!)}',
                            style: const TextStyle(color: AppColors.muted),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: w.claimed
                                  ? AppColors.success.withValues(alpha: 0.15)
                                  : AppColors.orange.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              w.claimed ? 'TOPSHIRILGAN' : 'KUTILMOQDA',
                              style: TextStyle(
                                color: w.claimed
                                    ? AppColors.success
                                    : AppColors.orange,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!w.claimed)
                      ElevatedButton(
                        onPressed: () => _claim(context, w.id),
                        child: const Text('TOPSHIRILDI'),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _claim(BuildContext context, String id) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<WinnerService>().markClaimed(id);
      messenger.showSnackBar(
        const SnackBar(content: Text('Sovrin topshirildi deb belgilandi')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Bad state: ', '')),
        ),
      );
    }
  }
}
