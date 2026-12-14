/// Kontrak untuk objek yang dapat dipesan.
abstract interface class BisaDipesan {
  /// Memeriksa apakah kapasitas cukup untuk peserta.
  bool cocokUntukPeserta(int jumlahPeserta);
}

/// Kontrak untuk objek yang dapat mengirim pemberitahuan.
abstract interface class PengirimNotifikasi {
  /// Mengirim pesan pemberitahuan.
  void kirim(String penerima, String pesan);
}

/// Kontrak untuk objek yang memiliki identitas.
abstract interface class MemilikiIdentitas {
  /// Mengembalikan identitas objek.
  String get id;
}
