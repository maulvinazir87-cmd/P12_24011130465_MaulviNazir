import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/prefs_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _userC = TextEditingController();
  final _passC = TextEditingController();

  @override
  void dispose() {
    _userC.dispose();
    _passC.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_formKey.currentState!.validate()) return;
    // Password TIDAK disimpan, hanya nama pengguna sebagai penanda sesi
    await PrefsService.saveLoginSession(_userC.text.trim());
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
          children: [
            Container(
              width: 68,
              height: 68,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(
                Icons.waving_hand_rounded,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Senang bertemu\nkembali.',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Masuk untuk melanjutkan ke ruang pribadi Anda.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 28),
            TextFormField(
              controller: _userC,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_outline_rounded),
                labelText: 'Nama pengguna',
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Minimal 3 karakter'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passC,
              obscureText: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.lock_outline_rounded),
                labelText: 'Password',
              ),
              validator: (v) =>
                  (v == null || v.length < 4) ? 'Minimal 4 karakter' : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _masuk,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Masuk'),
            ),
          ],
        ),
      ),
    );
  }
}
