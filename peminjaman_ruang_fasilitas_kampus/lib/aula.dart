import 'ruang.dart';

/// Ruangan berkapasitas besar untuk acara kampus.
class Aula extends Ruang {
  /// Membuat aula.
  Aula({
  required super.id,
  required super.nama,
  required super.kapasitas,
}) : super.baru();

  @override
  String get jenisRuang => 'Aula';
}
