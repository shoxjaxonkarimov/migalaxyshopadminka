import 'package:cloud_firestore/cloud_firestore.dart';

class Prize {
  const Prize({
    required this.id,
    required this.name,
    required this.emoji,
    required this.quantity,
    required this.remainingQuantity,
    required this.probability,
    required this.active,
    required this.displayOrder,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String emoji;
  final int quantity;
  final int remainingQuantity;
  final double probability;
  final bool active;
  final int displayOrder;
  final DateTime? createdAt;

  /// Baraban / ro‘yxatda ko‘rinadigan matn: "📱 Telefon"
  String get displayName {
    final n = name.trim();
    final e = emoji.trim();
    if (e.isEmpty) return n;
    if (n.startsWith(e)) return n;
    return '$e $n'.trim();
  }

  factory Prize.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawName = (data['name'] as String?)?.trim() ??
        (data['nomi'] as String?)?.trim() ??
        '';
    final emoji = (data['emoji'] as String?)?.trim() ??
        (data['stiker'] as String?)?.trim() ??
        '';
    return Prize(
      id: doc.id,
      name: rawName,
      emoji: emoji,
      quantity: (data['quantity'] as num?)?.toInt() ??
          (data['miqdor'] as num?)?.toInt() ??
          0,
      remainingQuantity: (data['remainingQuantity'] as num?)?.toInt() ??
          (data['qolgan'] as num?)?.toInt() ??
          (data['quantity'] as num?)?.toInt() ??
          0,
      probability: (data['probability'] as num?)?.toDouble() ??
          (data['ehtimol'] as num?)?.toDouble() ??
          1,
      active: data['active'] as bool? ?? data['faol'] as bool? ?? true,
      displayOrder: (data['displayOrder'] as num?)?.toInt() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap({bool includeCreatedAt = false}) {
    final shown = displayName;
    return {
      // Baraban (Migalaxyshop / Vercel) o‘qiydigan asosiy maydonlar
      'name': shown,
      'emoji': emoji.trim(),
      'nomi': shown,
      'label': shown,
      'quantity': quantity,
      'remainingQuantity': remainingQuantity,
      'probability': probability,
      'active': active,
      'displayOrder': displayOrder,
      'imageUrl': '',
      if (includeCreatedAt) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Prize copyWith({
    String? name,
    String? emoji,
    int? quantity,
    int? remainingQuantity,
    double? probability,
    bool? active,
    int? displayOrder,
  }) {
    return Prize(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      quantity: quantity ?? this.quantity,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      probability: probability ?? this.probability,
      active: active ?? this.active,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt,
    );
  }
}
