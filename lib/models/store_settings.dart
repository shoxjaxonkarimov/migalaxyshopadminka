import 'package:cloud_firestore/cloud_firestore.dart';

class StoreSettings {
  const StoreSettings({
    required this.storeName,
    required this.telegramLink,
    required this.telegramUsername,
    required this.instagramLink,
    required this.maxSpins,
    required this.campaignActive,
    required this.storeLogo,
    required this.campaignBanner,
  });

  final String storeName;
  final String telegramLink;
  final String telegramUsername;
  final String instagramLink;
  final int maxSpins;
  final bool campaignActive;
  final String storeLogo;
  final String campaignBanner;

  static const defaults = StoreSettings(
    storeName: 'MIGALAXYSHOP',
    telegramLink: '',
    telegramUsername: '',
    instagramLink: '',
    maxSpins: 1,
    campaignActive: false,
    storeLogo: '',
    campaignBanner: '',
  );

  factory StoreSettings.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return StoreSettings(
      storeName: (data['storeName'] as String?)?.trim() ?? defaults.storeName,
      telegramLink: (data['telegramLink'] as String?)?.trim() ?? '',
      telegramUsername: (data['telegramUsername'] as String?)?.trim() ?? '',
      instagramLink: (data['instagramLink'] as String?)?.trim() ?? '',
      maxSpins: (data['maxSpins'] as num?)?.toInt() ?? defaults.maxSpins,
      campaignActive: data['campaignActive'] as bool? ?? false,
      storeLogo: (data['storeLogo'] as String?)?.trim() ?? '',
      campaignBanner: (data['campaignBanner'] as String?)?.trim() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'storeName': storeName.trim(),
      'telegramLink': telegramLink.trim(),
      'telegramUsername': telegramUsername.trim(),
      'instagramLink': instagramLink.trim(),
      'maxSpins': maxSpins,
      'campaignActive': campaignActive,
      'storeLogo': storeLogo.trim(),
      'campaignBanner': campaignBanner.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  StoreSettings copyWith({
    String? storeName,
    String? telegramLink,
    String? telegramUsername,
    String? instagramLink,
    int? maxSpins,
    bool? campaignActive,
    String? storeLogo,
    String? campaignBanner,
  }) {
    return StoreSettings(
      storeName: storeName ?? this.storeName,
      telegramLink: telegramLink ?? this.telegramLink,
      telegramUsername: telegramUsername ?? this.telegramUsername,
      instagramLink: instagramLink ?? this.instagramLink,
      maxSpins: maxSpins ?? this.maxSpins,
      campaignActive: campaignActive ?? this.campaignActive,
      storeLogo: storeLogo ?? this.storeLogo,
      campaignBanner: campaignBanner ?? this.campaignBanner,
    );
  }
}
