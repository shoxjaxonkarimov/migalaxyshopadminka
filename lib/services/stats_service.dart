import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';

import '../models/dashboard_stats.dart';
import '../models/store_settings.dart';

class StatsService {
  StatsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<DashboardStats> watchStats() {
    final users$ = _firestore.collection('users').snapshots();
    final winners$ = _firestore.collection('winners').snapshots();
    final prizes$ = _firestore.collection('sovrunlar').snapshots();
    final settings$ =
        _firestore.collection('settings').doc('store').snapshots();

    return CombineLatestStream.combine4(
      users$,
      winners$,
      prizes$,
      settings$,
      (users, winners, prizes, settingsSnap) {
        final settings = settingsSnap.exists
            ? StoreSettings.fromDoc(settingsSnap)
            : StoreSettings.defaults;

        var totalSpins = 0;
        for (final doc in users.docs) {
          final data = doc.data();
          totalSpins += (data['spinsUsed'] as num?)?.toInt() ??
              (data['spinCount'] as num?)?.toInt() ??
              0;
        }

        var totalPrizes = 0;
        var remainingPrizes = 0;
        for (final doc in prizes.docs) {
          final data = doc.data();
          totalPrizes += (data['quantity'] as num?)?.toInt() ?? 0;
          remainingPrizes +=
              (data['remainingQuantity'] as num?)?.toInt() ?? 0;
        }

        var claimed = 0;
        for (final doc in winners.docs) {
          if (doc.data()['claimed'] == true) claimed++;
        }

        return DashboardStats(
          totalUsers: users.size,
          totalSpins: totalSpins,
          totalWinners: winners.size,
          totalPrizes: totalPrizes,
          remainingPrizes: remainingPrizes,
          claimedPrizes: claimed,
          pendingPrizes: winners.size - claimed,
          campaignActive: settings.campaignActive,
        );
      },
    );
  }
}
