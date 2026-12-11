import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/store_settings.dart';
import '../services/image_pick_service.dart';
import '../services/settings_service.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Sozlamalar',
      child: StreamBuilder<StoreSettings>(
        stream: context.read<SettingsService>().watchSettings(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorView(message: snapshot.error.toString());
          }
          if (!snapshot.hasData) return const LoadingView();
          return _SettingsForm(initial: snapshot.data!);
        },
      ),
    );
  }
}

class _SettingsForm extends StatefulWidget {
  const _SettingsForm({required this.initial});

  final StoreSettings initial;

  @override
  State<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<_SettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _storeName;
  late final TextEditingController _telegramLink;
  late final TextEditingController _telegramUsername;
  late final TextEditingController _instagramLink;
  late final TextEditingController _maxSpins;
  late bool _campaignActive;
  late String _storeLogo;
  late String _campaignBanner;
  bool _saving = false;
  bool _dirty = false;
  String? _message;
  String? _error;

  @override
  void initState() {
    super.initState();
    final s = widget.initial;
    _storeName = TextEditingController(text: s.storeName);
    _telegramLink = TextEditingController(text: s.telegramLink);
    _telegramUsername = TextEditingController(text: s.telegramUsername);
    _instagramLink = TextEditingController(text: s.instagramLink);
    _maxSpins = TextEditingController(text: '${s.maxSpins}');
    _campaignActive = s.campaignActive;
    _storeLogo = s.storeLogo;
    _campaignBanner = s.campaignBanner;
  }

  @override
  void dispose() {
    _storeName.dispose();
    _telegramLink.dispose();
    _telegramUsername.dispose();
    _instagramLink.dispose();
    _maxSpins.dispose();
    super.dispose();
  }

  Future<void> _upload(String folder, void Function(String url) apply) async {
    try {
      final picked = await context.read<ImagePickService>().pickFromGallery();
      if (picked == null) return;
      if (!mounted) return;
      final storage = context.read<StorageService>();
      final url = await storage.uploadImage(
        folder: folder,
        bytes: picked.bytes,
        fileName: picked.fileName,
      );
      setState(() {
        apply(url);
        _dirty = true;
      });
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Bad state: ', ''));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
      _message = null;
    });
    try {
      final settings = StoreSettings(
        storeName: _storeName.text,
        telegramLink: _telegramLink.text,
        telegramUsername: _telegramUsername.text,
        instagramLink: _instagramLink.text,
        maxSpins: int.parse(_maxSpins.text.trim()),
        campaignActive: _campaignActive,
        storeLogo: _storeLogo,
        campaignBanner: _campaignBanner,
      );
      await context.read<SettingsService>().saveSettings(settings);
      setState(() {
        _message = 'Sozlamalar saqlandi';
        _dirty = false;
      });
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      onChanged: () => _dirty = true,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SwitchListTile(
            value: _campaignActive,
            onChanged: (v) => setState(() {
              _campaignActive = v;
              _dirty = true;
            }),
            activeThumbColor: AppColors.orange,
            title: const Text('Aksiya faol'),
            subtitle: Text(
              _campaignActive ? 'Lucky Wheel ochiq' : 'Aylantirish bloklangan',
              style: const TextStyle(color: AppColors.muted),
            ),
            tileColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _storeName,
            decoration: const InputDecoration(labelText: 'Do‘kon nomi'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Majburiy' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _telegramLink,
            decoration: const InputDecoration(labelText: 'Telegram link'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _telegramUsername,
            decoration:
                const InputDecoration(labelText: 'Telegram username'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _instagramLink,
            decoration: const InputDecoration(labelText: 'Instagram link'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _maxSpins,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Max spins',
              helperText: 'Serverda tekshiriladi',
            ),
            validator: (v) {
              final n = int.tryParse(v?.trim() ?? '');
              if (n == null || n < 0) return 'Noto‘g‘ri';
              return null;
            },
          ),
          const SizedBox(height: 20),
          _ImagePickerTile(
            title: 'Store logo',
            url: _storeLogo,
            onPick: () => _upload('branding', (url) => _storeLogo = url),
          ),
          const SizedBox(height: 12),
          _ImagePickerTile(
            title: 'Campaign banner',
            url: _campaignBanner,
            onPick: () => _upload('banners', (url) => _campaignBanner = url),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.danger)),
          ],
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(_message!, style: const TextStyle(color: AppColors.success)),
          ],
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : Text(_dirty ? 'Saqlash *' : 'Saqlash'),
          ),
        ],
      ),
    );
  }
}

class _ImagePickerTile extends StatelessWidget {
  const _ImagePickerTile({
    required this.title,
    required this.url,
    required this.onPick,
  });

  final String title;
  final String url;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (url.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: url,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            )
          else
            const Text(
              'Rasm yuklanmagan',
              style: TextStyle(color: AppColors.muted),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Telefondan rasm yuklash'),
          ),
        ],
      ),
    );
  }
}
