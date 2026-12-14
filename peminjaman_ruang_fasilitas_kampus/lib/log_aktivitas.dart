/// Mixin untuk mencatat aktivitas objek.
mixin LogAktivitas {
  final List<String> _log = [];

  /// Mengambil catatan aktivitas tanpa mengizinkan perubahan dari luar.
  List<String> get catatanAktivitas => List.unmodifiable(_log);

  /// Menambahkan catatan aktivitas dengan waktu pencatatan.
  void catat(String pesan) {
    _log.add('${DateTime.now().toIso8601String()} - $pesan');
  }
}
