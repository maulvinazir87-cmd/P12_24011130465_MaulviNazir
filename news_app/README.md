# news_app — BAB 7 REST API (Pertemuan 11) + BAB 8 Offline Cache (Pertemuan 12)

## Pertemuan 12 — Latihan 8.3: Offline Cache dengan Hive

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # membuat ulang post.g.dart
flutter run                                                 # jalankan ulang penuh, bukan hot reload
```

- Kode baru: `lib/latihan83_offline/` (menu **04 · Latihan 8.3**).
- File Pertemuan 11 yang diubah: `models/post.dart`, `main.dart`, `home_page.dart`.
- `pakaiMock` harus `false` agar kondisi offline bisa diamati.
- Bonus 3 (eviction cache) dipanggil di `main()`.
- Uji offline: buka Latihan 8.3 saat online, aktifkan airplane mode, tutup
  aplikasi sepenuhnya, buka lagi, lalu matikan airplane mode.

---

# Catatan Pertemuan 11

Proyek ini mengimplementasikan seluruh latihan Modul Praktikum Pemrograman
Mobile Pertemuan 11 (BAB 7), lengkap dengan desain UI/UX Material 3 yang
dimodernisasi, dan **bonus infinite scroll** sudah terpasang di Latihan 7.2.

## 1. Setup Proyek

```bash
flutter create news_app
cd news_app
flutter pub add http dio flutter_riverpod image_picker
```

Setelah itu, **ganti/isi** folder `lib/` pada proyek hasil `flutter create`
dengan seluruh isi folder `lib/` yang ada di paket ini (timpa file
`lib/main.dart` bawaan). Anda juga boleh memakai `pubspec.yaml` yang
disertakan sebagai referensi dependency.

```bash
flutter pub get
```

## 2. Izin Android

Izin internet berikut sudah tercantum di
`android/app/src/main/AndroidManifest.xml`. Jika Anda menyalin kode ke project
Flutter baru, tambahkan baris ini tepat di bawah `<manifest ...>` dan
**sebelum** `<application>` (lihat juga
`android_manifest_reference/AndroidManifest_snippet.xml`):

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

**Jangan** menambahkan izin `CAMERA` — `image_picker` memakai aplikasi
kamera bawaan, sehingga mendeklarasikan izin CAMERA tanpa meminta saat
runtime justru menyebabkan `SecurityException`.

## 3. Izin iOS (opsional, jika memakai Mac)

Lihat `ios_reference/Info_plist_snippet.xml` — tambahkan dua key
`NSPhotoLibraryUsageDescription` dan `NSCameraUsageDescription` ke dalam
`ios/Runner/Info.plist`.

## 4. Menjalankan

```bash
flutter run
```

Karena `image_picker` adalah plugin native, setelah `flutter pub add`
**hentikan aplikasi lalu jalankan ulang** (`flutter run`) — hot reload/hot
restart saja tidak cukup untuk Bagian C.

Bagian A–B bisa dijalankan di Chrome; Bagian C (upload foto) **wajib** di
emulator/HP Android karena `Image.file` tidak didukung di web.

## 5. Struktur Folder

```
lib/
├── main.dart                     # ProviderScope + tema Material 3
├── home_page.dart                # Menu utama (banner + kartu menu)
├── core/
│   ├── api_exception.dart
│   └── dio_error.dart
├── models/
│   ├── post.dart
│   └── user.dart
├── widgets/
│   ├── error_view.dart
│   ├── post_card.dart
│   └── gradient_avatar.dart      # avatar inisial bergradasi (dipakai di 7.1)
├── latihan71_http/                # Bagian A
│   ├── api_service.dart
│   ├── post_list_screen.dart
│   └── post_detail_screen.dart
├── latihan72_dio/                 # Bagian B (+ bonus infinite scroll)
│   ├── dio_client.dart
│   ├── post_repository.dart
│   ├── post_repository_impl.dart
│   ├── mock_post_repository.dart
│   ├── post_providers.dart
│   ├── post_list_dio_screen.dart
│   ├── post_detail_dio_screen.dart
│   └── post_form_screen.dart
└── latihan73_upload/               # Bagian C
    ├── upload_service.dart
    └── profile_screen.dart
```

## 6. Catatan Penting

- **JSONPlaceholder API tiruan**: POST/PUT/DELETE disimulasikan server,
  tidak benar-benar tersimpan. Setiap POST baru selalu mendapat `id: 101`
  dan **mengedit/menghapus post dengan id ≥ 101 akan error** — ini
  perilaku normal. Uji CRUD pada post id 1–100, atau set `pakaiMock = true`
  di `lib/latihan72_dio/post_providers.dart` untuk mode tanpa internet
  (45 post dummy di memori).
- **Bonus infinite scroll** sudah aktif di Latihan 7.2: `PostListNotifier`
  memiliki method `loadMore()` dan field `hasMore`/`isLoadingMore`;
  `PostListDioScreen` memasang `ScrollController` yang memanggil
  `loadMore()` ketika pengguna menggulir mendekati akhir daftar, dengan
  footer loader di bawah list.
- **Riverpod 3**: `ProviderScope` dibungkus dengan
  `retry: (retryCount, error) => null` agar error state terlihat saat
  pengujian (tidak dicoba ulang otomatis).
- Semua `Future` disimpan di state dan dibuat di `initState()` (bukan di
  `build()`); semua `TextEditingController`/`ScrollController` di-`dispose()`;
  pengecekan `mounted`/`context.mounted` dilakukan setelah setiap `await`
  sebelum memakai `BuildContext`.
