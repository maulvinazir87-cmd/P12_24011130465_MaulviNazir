# Praktikum Pemrograman Mobile - Pertemuan 12 (BAB 8)
| Folder | Bagian | Bonus |
|---|---|---|
| onboarding_app | A - Latihan 8.1 SharedPreferences + GoRouter | Dark mode tersimpan |
| todo_app | B - Latihan 8.2 SQLite | Ekspor CSV |
| news_app | C - Latihan 8.3 Hive offline cache (lanjutan Pertemuan 11) | Eviction cache |

Catatan: kode ini belum pernah dikompilasi atau dijalankan. Jalankan `flutter analyze` dan uji di perangkat.

## Bagian A dan B (proyek baru)
Folder ini hanya berisi `lib/` dan `pubspec.yaml`. Buat kerangka proyek dulu:

    flutter create onboarding_app      (atau todo_app)

Lalu timpa `lib/` dan `pubspec.yaml` hasil `flutter create` dengan isi folder di sini,
hapus `test/widget_test.dart` (masih merujuk aplikasi contoh bawaan), kemudian:

    flutter pub get
    flutter analyze
    flutter run

Bagian B wajib di emulator/HP Android (sqflite tidak berjalan di Chrome).

### Langkah B10 (migrasi v1 -> v2) - WAJIB dilakukan sendiri
`_dbVersion` sengaja masih 1.
1. Jalankan, tambahkan minimal 6 tugas di 3 kategori (beberapa bertenggat kemarin).
2. Ubah `_dbVersion = 1` menjadi `2` di `lib/db/database_helper.dart`.
3. Hentikan aplikasi, `flutter run` lagi (jangan uninstall).
4. Screenshot log `Migrasi database v1 -> v2`. Jalankan sekali lagi: log tidak muncul.
5. Kumpulkan kode dengan versi 2.

## Bagian C (news_app)
Folder `news_app` adalah proyek Pertemuan 11 lengkap yang sudah diperbarui.

    flutter pub get
    dart run build_runner build --delete-conflicting-outputs
    flutter analyze
    flutter run

`lib/models/post.g.dart` ditulis manual mengikuti format generator; perintah build_runner
di atas akan menggantinya dengan hasil asli. `pubspec.lock` diperbarui otomatis oleh `pub get`.
