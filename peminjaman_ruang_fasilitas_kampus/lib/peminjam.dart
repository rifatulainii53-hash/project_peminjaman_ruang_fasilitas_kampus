import 'kemampuan.dart';

/// Data orang yang mengajukan peminjaman.
class Peminjam implements MemilikiIdentitas {
  @override
  final String id;
  final String nama;
  final String peran;
  final bool didampingiDosen;

  /// Membuat data peminjam.
  Peminjam({
    required this.id,
    required this.nama,
    required this.peran,
    this.didampingiDosen = false,
  }) {
    if (id.trim().isEmpty || nama.trim().isEmpty || peran.trim().isEmpty) {
      throw ArgumentError('Identitas peminjam harus lengkap.');
    }
  }

  /// Menentukan apakah peminjam memenuhi aturan peminjaman laboratorium.
  bool get bolehMeminjamLaboratorium =>
      peran.toLowerCase() == 'dosen' ||
      (peran.toLowerCase() == 'mahasiswa' && didampingiDosen);

  @override
  String toString() => '$nama ($peran)';
}
