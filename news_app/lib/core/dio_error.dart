import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Mengubah setiap tipe [DioException] menjadi [ApiException] dengan pesan
/// yang dapat dipahami pengguna. Dipakai di Bagian B (Repository) dan
/// Bagian C (UploadService).
ApiException mapDioError(DioException e) {
  final code = e.response?.statusCode;

  final pesan = switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      'Koneksi lambat, silakan coba lagi',
    DioExceptionType.connectionError => 'Tidak ada koneksi internet',
    DioExceptionType.cancel => 'Permintaan dibatalkan',
    DioExceptionType.badResponse => switch (code) {
        401 => 'Sesi berakhir, silakan login ulang (401)',
        403 => 'Anda tidak memiliki akses (403)',
        404 => 'Data tidak ditemukan (404)',
        _ when code != null && code >= 500 => 'Server sedang bermasalah ($code)',
        _ => 'Permintaan ditolak server ($code)',
      },
    _ => 'Terjadi kesalahan, silakan coba lagi',
  };

  return ApiException(pesan);
}
