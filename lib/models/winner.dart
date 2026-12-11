import 'package:cloud_firestore/cloud_firestore.dart';

class Winner {
  const Winner({
    required this.id,
    required this.userName,
    required this.telegramId,
    required this.prizeId,
    required this.prizeName,
    required this.wonAt,
    required this.claimed,
    this.claimedAt,
    this.claimedBy,
  });

  final String id;
  final String userName;
  final String telegramId;
  final String prizeId;
  final String prizeName;
  final DateTime? wonAt;
  final bool claimed;
  final DateTime? claimedAt;
  final String? claimedBy;

  factory Winner.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Winner(
      id: doc.id,
      userName: (data['userName'] as String?)?.trim() ??
          (data['name'] as String?)?.trim() ??
          'Noma\'lum',
      telegramId: '${data['telegramId'] ?? data['telegram_id'] ?? ''}',
      prizeId: (data['prizeId'] as String?) ?? '',
      prizeName: (data['prizeName'] as String?)?.trim() ?? '',
      wonAt: (data['wonAt'] as Timestamp?)?.toDate() ??
          (data['createdAt'] as Timestamp?)?.toDate(),
      claimed: data['claimed'] as bool? ?? false,
      claimedAt: (data['claimedAt'] as Timestamp?)?.toDate(),
      claimedBy: data['claimedBy'] as String?,
    );
  }
}
