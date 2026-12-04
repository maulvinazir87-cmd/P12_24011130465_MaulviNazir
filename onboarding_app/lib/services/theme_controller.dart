import 'package:flutter/material.dart';

import 'prefs_service.dart';

/// Bonus 1: tema disimpan dalam ValueNotifier agar perubahan langsung
/// terlihat tanpa restart. Variabel top-level bersifat lazy, sehingga nilai
/// awalnya baru dibaca setelah PrefsService.init() selesai di main().
final themeMode = ValueNotifier<ThemeMode>(
  PrefsService.isDarkMode() ? ThemeMode.dark : ThemeMode.light,
);
