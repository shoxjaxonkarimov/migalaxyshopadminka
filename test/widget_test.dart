import 'package:flutter_test/flutter_test.dart';
import 'package:migalaxyshopadminka/models/store_settings.dart';

void main() {
  test('StoreSettings defaults', () {
    expect(StoreSettings.defaults.storeName, 'MIGALAXYSHOP');
    expect(StoreSettings.defaults.maxSpins, 1);
    expect(StoreSettings.defaults.campaignActive, isFalse);
  });
}
