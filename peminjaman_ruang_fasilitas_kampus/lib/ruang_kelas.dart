import 'ruang.dart';

/// Ruangan untuk kegiatan perkuliahan umum.
class RuangKelas extends Ruang {
  /// Membuat ruang kelas.
 RuangKelas({
  required super.id,
  required super.nama,
  required super.kapasitas,
}) : super.baru();

  @override
  String get jenisRuang => 'Ruang Kelas';
}
