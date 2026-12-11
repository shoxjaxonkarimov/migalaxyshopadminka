import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/prize.dart';
import '../services/prize_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

const _prizeEmojis = <String>[
  '📱',
  '🎧',
  '⌚',
  '💻',
  '🎮',
  '🔊',
  '🎁',
  '💰',
  '🎫',
  '🏆',
  '📦',
  '💎',
  '🧧',
  '❄️',
  '🎉',
];

class PrizesScreen extends StatelessWidget {
  const PrizesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Sovrinlar',
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.orange,
        foregroundColor: AppColors.white,
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Sovrin qo‘shish'),
      ),
      child: StreamBuilder<List<Prize>>(
        stream: context.read<PrizeService>().watchPrizes(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            final msg = snapshot.error.toString();
            if (msg.contains('permission-denied')) {
              return const ErrorView(
                message:
                    'Firebase Rules yopiq. Firebase Console → Firestore → Rules '
                    'ichiga allow read, write: if true; qo‘ying va Publish bosing.',
              );
            }
            return ErrorView(message: msg);
          }
          if (!snapshot.hasData) return const LoadingView();

          final prizes = snapshot.data!;
          if (prizes.isEmpty) {
            return const Center(
              child: Text(
                'Sovrinlar yo‘q. Yangi sovrin qo‘shing.',
                style: TextStyle(color: AppColors.muted),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            itemCount: prizes.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final prize = prizes[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        prize.emoji.isNotEmpty ? prize.emoji : '🎁',
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  prize.displayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Switch(
                                value: prize.active,
                                activeThumbColor: AppColors.orange,
                                onChanged: (v) async {
                                  try {
                                    await context
                                        .read<PrizeService>()
                                        .setActive(prize.id, v);
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(content: Text('$e')),
                                      );
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 6,
                            children: [
                              _chip(
                                'Qoldi: ${prize.remainingQuantity}/${prize.quantity}',
                              ),
                              _chip('Ehtimol: ${prize.probability}'),
                              _chip(prize.active ? 'Faol' : 'Faolsiz'),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              TextButton(
                                onPressed: () =>
                                    _openEditor(context, prize: prize),
                                child: const Text('Tahrirlash'),
                              ),
                              TextButton(
                                onPressed: () => _delete(context, prize),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.danger,
                                ),
                                child: const Text('O‘chirish'),
                              ),
                            ],
                          ),
                        ],
                      ),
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

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }

  Future<void> _delete(BuildContext context, Prize prize) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Sovrinni o‘chirish'),
        content: Text('"${prize.displayName}" o‘chirilsinmi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Bekor'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('O‘chirish'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await context.read<PrizeService>().deletePrize(prize.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _openEditor(BuildContext context, {Prize? prize}) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PrizeEditorDialog(prize: prize),
    );
  }
}

class PrizeEditorDialog extends StatefulWidget {
  const PrizeEditorDialog({super.key, this.prize});

  final Prize? prize;

  @override
  State<PrizeEditorDialog> createState() => _PrizeEditorDialogState();
}

class _PrizeEditorDialogState extends State<PrizeEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _quantity;
  late final TextEditingController _remaining;
  late final TextEditingController _probability;
  late bool _active;
  late String _emoji;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.prize;
    _name = TextEditingController(text: p?.name ?? '');
    _quantity = TextEditingController(text: '${p?.quantity ?? 10}');
    _remaining =
        TextEditingController(text: '${p?.remainingQuantity ?? 10}');
    _probability = TextEditingController(text: '${p?.probability ?? 1}');
    _active = p?.active ?? true;
    _emoji = p?.emoji ?? '🎁';
  }

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _remaining.dispose();
    _probability.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final prize = Prize(
        id: widget.prize?.id ?? '',
        name: _name.text,
        emoji: _emoji,
        quantity: int.parse(_quantity.text.trim()),
        remainingQuantity: int.parse(_remaining.text.trim()),
        probability: double.parse(_probability.text.trim()),
        active: _active,
        displayOrder: widget.prize?.displayOrder ?? 0,
        createdAt: widget.prize?.createdAt,
      );
      final service = context.read<PrizeService>();
      if (widget.prize == null) {
        await service.createPrize(prize);
      } else {
        await service.updatePrize(prize);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(widget.prize == null ? 'Yangi sovrin' : 'Sovrinni tahrirlash'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Emoji / stiker',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in _prizeEmojis)
                      InkWell(
                        onTap: () => setState(() => _emoji = e),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _emoji == e
                                ? AppColors.orange.withValues(alpha: 0.25)
                                : AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _emoji == e
                                  ? AppColors.orange
                                  : AppColors.border,
                              width: _emoji == e ? 2 : 1,
                            ),
                          ),
                          child: Text(e, style: const TextStyle(fontSize: 22)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: 'Sovrin nomi',
                    prefixText: '$_emoji ',
                    helperText: 'Barabanda shu nom + emoji chiqadi',
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Majburiy' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _quantity,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Miqdor'),
                        validator: _intValidator,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _remaining,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Qolgan'),
                        validator: _intValidator,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _probability,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Ehtimollik (weight)',
                    helperText: 'Baraban uchun og‘irlik',
                  ),
                  validator: (v) {
                    final n = double.tryParse(v?.trim() ?? '');
                    if (n == null || n < 0) return 'Noto‘g‘ri qiymat';
                    return null;
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Faol'),
                  value: _active,
                  activeThumbColor: AppColors.orange,
                  onChanged: (v) => setState(() => _active = v),
                ),
                if (_error != null)
                  Text(
                    _error!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Bekor'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              : const Text('Saqlash'),
        ),
      ],
    );
  }

  String? _intValidator(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null || n < 0) return 'Noto‘g‘ri';
    return null;
  }
}
