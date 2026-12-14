import 'ruang.dart';

/// Ruangan praktikum yang peminjamannya memiliki aturan pendamping dosen.
class Laboratorium extends Ruang {
  /// Membuat laboratorium.
  Laboratorium({
    required super.id,
    required super.nama,
    required super.kapasitas,
  }) : super.baru();

  @override
  String get jenisRuang => 'Laboratorium';
}
