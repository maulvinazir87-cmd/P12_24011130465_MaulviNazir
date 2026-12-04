import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/api_exception.dart';
import 'upload_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _maksByte = 2 * 1024 * 1024;

  final _picker = ImagePicker();
  final _service = UploadService();

  String? _fotoUrl;
  File? _preview;
  double? _progress;

  void _snack(String pesan, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(pesan),
      backgroundColor: error ? Colors.red : null,
    ));
  }

  Future<void> _pickImage() async {
    final sumber = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 12, bottom: 4),
              child: Text('Pilih Sumber Foto',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (sumber == null) return;

    final XFile? dipilih = await _picker.pickImage(source: sumber);
    if (dipilih == null) return;

    final ukuran = await dipilih.length();
    if (!mounted) return;
    if (ukuran > _maksByte) {
      final mb = (ukuran / (1024 * 1024)).toStringAsFixed(1);
      _snack('Ukuran foto $mb MB, maksimal 2 MB', error: true);
      return;
    }
    setState(() => _preview = File(dipilih.path));
  }

  Future<void> _uploadImage(File imageFile) async {
    setState(() => _progress = 0);
    try {
      final url = await _service.uploadFoto(
        imageFile,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      if (!mounted) return;
      setState(() {
        _fotoUrl = url;
        _preview = null;
      });
      _snack('Foto profil berhasil diperbarui');
    } on ApiException catch (e) {
      if (mounted) _snack(e.message, error: true);
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  Widget _avatar() {
    const d = 130.0;
    final scheme = Theme.of(context).colorScheme;

    Widget inner;
    if (_preview != null) {
      inner = ClipOval(
          child: Image.file(_preview!, width: d, height: d, fit: BoxFit.cover));
    } else {
      inner = CircleAvatar(
        radius: d / 2,
        backgroundColor: scheme.surfaceContainerHighest,
        backgroundImage: _fotoUrl != null ? NetworkImage(_fotoUrl!) : null,
        child: _fotoUrl == null
            ? Icon(Icons.person, size: 60, color: scheme.onSurfaceVariant)
            : null,
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [scheme.primary, scheme.tertiary]),
      ),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration:
            BoxDecoration(shape: BoxShape.circle, color: scheme.surface),
        child: inner,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Foto profil'),
            Text(
              'LATIHAN 7.3  /  MULTIPART UPLOAD',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF143D35), Color(0xFF267462)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.35)),
                  ),
                  child: _avatar(),
                ),
                const SizedBox(height: 17),
                const Text(
                  'Mahasiswa Flutter',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'mahasiswa@contoh.ac.id',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 17),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_user_rounded,
                          size: 15, color: Color(0xFFFFC58C)),
                      SizedBox(width: 7),
                      Text(
                        'PROFIL PEMBACA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Foto profil',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF202A27),
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih foto yang jelas. Ukuran maksimal 2 MB.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE7E9E4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child:
                      Icon(Icons.cloud_upload_outlined, color: scheme.primary),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Unggah dengan aman',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: const Color(0xFF202A27),
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Foto dikirim sebagai multipart dan progres unggahan ditampilkan langsung.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (progress != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: progress, minHeight: 8),
            ),
            const SizedBox(height: 8),
            Text(
              'Mengunggah ${(progress * 100).toStringAsFixed(0)}%',
              textAlign: TextAlign.center,
            ),
          ] else if (_preview != null)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _preview = null),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _uploadImage(_preview!),
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            )
          else
            FilledButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Pilih foto'),
            ),
        ],
      ),
    );
  }
}
