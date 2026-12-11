import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool? _needsFirstAdmin;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMode();
  }

  Future<void> _loadMode() async {
    try {
      final needs = await context.read<AuthService>().needsFirstAdmin();
      if (mounted) setState(() => _needsFirstAdmin = needs);
    } catch (_) {
      if (mounted) setState(() => _needsFirstAdmin = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthService>();
      if (_needsFirstAdmin == true) {
        await auth.createFirstAdmin(
          email: _email.text,
          password: _password.text,
        );
      } else {
        await auth.signIn(
          email: _email.text,
          password: _password.text,
        );
      }
      if (mounted) context.go('/dashboard');
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _mapAuthError(e));
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    return switch (e.code) {
      'email-already-in-use' => 'Bu email band.',
      'invalid-email' => 'Email noto‘g‘ri.',
      'weak-password' => 'Parol juda oddiy (kamida 6 belgi).',
      'user-not-found' || 'wrong-password' || 'invalid-credential' =>
        'Email yoki parol noto‘g‘ri.',
      'too-many-requests' => 'Juda ko‘p urinish. Keyinroq urinib ko‘ring.',
      _ => e.message ?? 'Kirish xatosi',
    };
  }

  @override
  Widget build(BuildContext context) {
    final setupMode = _needsFirstAdmin == true;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.background,
              Color(0xFF16110C),
              AppColors.background,
            ],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              margin: const EdgeInsets.all(20),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: _needsFirstAdmin == null
                    ? const SizedBox(
                        height: 160,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.orange,
                          ),
                        ),
                      )
                    : Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppColors.orange, AppColors.gold],
                                ),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.casino,
                                color: AppColors.white,
                                size: 32,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'MIGALAXYSHOP',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              setupMode
                                  ? 'Birinchi adminni yarating'
                                  : 'Admin paneliga kirish',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.muted),
                            ),
                            if (setupMode) ...[
                              const SizedBox(height: 12),
                              const Text(
                                'O‘zingiz email va parol tanlang. '
                                'Keyin shu hisob bilan kirasiz.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            const SizedBox(height: 28),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Email kiriting';
                                }
                                if (!v.contains('@')) return 'Email noto‘g‘ri';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              decoration: InputDecoration(
                                labelText: setupMode
                                    ? 'Yangi parol'
                                    : 'Parol',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Parol kiriting';
                                }
                                if (v.length < 6) return 'Kamida 6 ta belgi';
                                return null;
                              },
                            ),
                            if (setupMode) ...[
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _confirm,
                                obscureText: _obscure,
                                decoration: const InputDecoration(
                                  labelText: 'Parolni tasdiqlang',
                                  prefixIcon: Icon(Icons.lock_outline),
                                ),
                                validator: (v) {
                                  if (v != _password.text) {
                                    return 'Parollar mos emas';
                                  }
                                  return null;
                                },
                              ),
                            ],
                            if (_error != null) ...[
                              const SizedBox(height: 14),
                              Text(
                                _error!,
                                style: const TextStyle(color: AppColors.danger),
                              ),
                            ],
                            const SizedBox(height: 22),
                            ElevatedButton(
                              onPressed: _loading ? null : _submit,
                              child: _loading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.white,
                                      ),
                                    )
                                  : Text(
                                      setupMode
                                          ? 'Admin yaratish'
                                          : 'Kirish',
                                    ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
