/// Induk exception untuk kesalahan yang dapat ditangani aplikasi.
class AplikasiException implements Exception {
  /// Pesan yang menjelaskan kegagalan.
  final String pesan;

  /// Data yang berkaitan dengan kegagalan.
  final Object? dataKegagalan;

  /// Membuat exception aplikasi.
  AplikasiException(this.pesan, {this.dataKegagalan});

  @override
  String toString() => pesan;
}

/// Exception ketika aturan bisnis dilanggar.
class AturanBisnisException extends AplikasiException {
  /// Membuat exception pelanggaran aturan.
  AturanBisnisException(super.pesan, {super.dataKegagalan});
}

/// Exception ketika data tidak ditemukan.
class DataTidakDitemukanException extends AplikasiException {
  /// Membuat exception data yang tidak ditemukan.
  DataTidakDitemukanException(super.pesan, {super.dataKegagalan});
}

/// Exception ketika layanan akademik gagal merespons.
class LayananAkademikException extends AplikasiException {
  /// Membuat exception layanan akademik.
  LayananAkademikException(super.pesan, {super.dataKegagalan});
}
