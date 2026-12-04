/// Exception yang membawa pesan ramah pengguna, siap ditampilkan di UI.
/// Dipakai di Bagian A (http), B (Dio/Repository), dan C (upload).
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
