import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/task.dart';
import '../models/task_category.dart';
import '../repositories/category_repository.dart';
import '../repositories/task_repository.dart';

/// Bonus 2: ekspor semua tugas ke CSV lalu bagikan.
class CsvExporter {
  final _taskRepo = TaskRepository();
  final _catRepo = CategoryRepository();

  /// Mengembalikan false bila belum ada tugas yang bisa diekspor.
  Future<bool> exportAndShare() async {
    final tasks = await _taskRepo.getAllTasks();
    if (tasks.isEmpty) return false;
    final categories = await _catRepo.getAll();

    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'daftar_tugas.csv'));
    await file.writeAsString(buildCsv(tasks, categories));

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Daftar Tugas',
      ),
    );
    return true;
  }

  static String buildCsv(List<Task> tasks, List<TaskCategory> categories) {
    final namaKategori = {for (final c in categories) c.id: c.name};
    final baris = <List<String>>[
      ['Judul', 'Kategori', 'Prioritas', 'Tenggat', 'Status'],
      for (final t in tasks)
        [
          t.title,
          namaKategori[t.categoryId] ?? '-',
          t.priority.label,
          t.dueDate == null ? '' : formatTanggal(t.dueDate!),
          t.isCompleted ? 'Selesai' : 'Belum',
        ],
    ];
    return baris.map((kolom) => kolom.map(_escape).join(',')).join('\r\n');
  }

  /// Teks berisi koma, tanda kutip, atau baris baru dibungkus tanda kutip;
  /// tanda kutip di dalamnya digandakan.
  static String _escape(String v) {
    if (!v.contains(RegExp('[",\r\n]'))) return v;
    return '"${v.replaceAll('"', '""')}"';
  }
}
