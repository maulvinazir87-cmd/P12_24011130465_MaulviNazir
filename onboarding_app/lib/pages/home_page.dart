import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/prefs_service.dart';
import '../services/theme_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _logout(BuildContext context) async {
    await PrefsService.clearSession();
    if (!context.mounted) return;
    context.go('/login');
  }

  Future<void> _reset(BuildContext context) async {
    await PrefsService.resetAll();
    themeMode.value = ThemeMode.light; // preferensi tema ikut kembali awal
    if (!context.mounted) return;
    context.go('/onboarding');
  }

  Future<void> _ubahTema(bool gelap) async {
    themeMode.value = gelap ? ThemeMode.dark : ThemeMode.light;
    await PrefsService.setDarkMode(gelap);
  }

  @override
  Widget build(BuildContext context) {
    final nama = PrefsService.getUsername() ?? '-';
    final loginAt = PrefsService.getLoginAt();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ruang Saya'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'DASHBOARD PRIBADI',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Halo, $nama.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 31,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .onPrimary
                          .withValues(alpha: 0.15),
                      child: Text(
                        nama[0].toUpperCase(),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nama,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.onPrimary,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            loginAt == null
                                ? 'Sesi Anda aktif'
                                : 'Aktif sejak ${loginAt.toLocal()}'
                                    .split('.')
                                    .first,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimary
                                  .withValues(alpha: 0.76),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.verified_rounded,
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Text(
                'Preferensi',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<ThemeMode>(
                valueListenable: themeMode,
                builder: (context, mode, _) => Card(
                  child: SwitchListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    secondary: Icon(
                      mode == ThemeMode.dark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                    ),
                    title: const Text('Mode gelap'),
                    subtitle: const Text('Simpan tampilan pilihan Anda'),
                    value: mode == ThemeMode.dark,
                    onChanged: _ubahTema,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () => _reset(context),
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('Reset semua data'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
