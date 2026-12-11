import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../services/image_pick_service.dart';
import '../services/prize_service.dart';
import '../services/settings_service.dart';
import '../services/stats_service.dart';
import '../services/storage_service.dart';
import '../services/winner_service.dart';

List<SingleChildWidget> buildAppProviders() {
  return [
    Provider(create: (_) => PrizeService()),
    Provider(create: (_) => SettingsService()),
    Provider(create: (_) => WinnerService()),
    Provider(create: (_) => StatsService()),
    Provider(create: (_) => StorageService()),
    Provider(create: (_) => ImagePickService()),
  ];
}
