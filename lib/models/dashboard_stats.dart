class DashboardStats {
  const DashboardStats({
    required this.totalUsers,
    required this.totalSpins,
    required this.totalWinners,
    required this.totalPrizes,
    required this.remainingPrizes,
    required this.claimedPrizes,
    required this.pendingPrizes,
    required this.campaignActive,
  });

  final int totalUsers;
  final int totalSpins;
  final int totalWinners;
  final int totalPrizes;
  final int remainingPrizes;
  final int claimedPrizes;
  final int pendingPrizes;
  final bool campaignActive;

  static const empty = DashboardStats(
    totalUsers: 0,
    totalSpins: 0,
    totalWinners: 0,
    totalPrizes: 0,
    remainingPrizes: 0,
    claimedPrizes: 0,
    pendingPrizes: 0,
    campaignActive: false,
  );
}
