import 'kemampuan.dart';
import 'fasilitas.dart';

/// Kelas abstrak dasar untuk semua jenis ruangan kampus.
abstract class Ruang implements BisaDipesan, Comparable<Ruang> {
  /// Kode unik ruangan.
  final String id;
  String _nama;
  int _kapasitas;
  final List<Fasilitas> _fasilitas = [];

  /// Constructor utama dengan kapasitas yang ditentukan.
  Ruang.baru({
    required this.id,
    required String nama,
    required int kapasitas,
  })  : _nama = nama,
        _kapasitas = kapasitas {
    _validasiIdentitas(nama);
    if (kapasitas <= 0) {
      throw ArgumentError('Kapasitas harus lebih dari nol.');
    }
  }

  /// Constructor alternatif dengan kapasitas standar 30 orang.
  Ruang.standar({required this.id, required String nama})
      : _nama = nama,
        _kapasitas = 30 {
    _validasiIdentitas(nama);
  }

  void _validasiIdentitas(String nama) {
    if (id.trim().isEmpty || nama.trim().isEmpty) {
      throw ArgumentError('ID dan nama ruangan wajib diisi.');
    }
  }

  /// Nama ruangan dengan setter tervalidasi.
  String get nama => _nama;
  set nama(String nilai) {
    if (nilai.trim().isEmpty) {
      throw ArgumentError('Nama ruangan tidak boleh kosong.');
    }
    _nama = nilai;
  }

  /// Kapasitas ruangan dengan setter tervalidasi.
  int get kapasitas => _kapasitas;
  set kapasitas(int nilai) {
    if (nilai <= 0) {
      throw ArgumentError('Kapasitas harus lebih dari nol.');
    }
    _kapasitas = nilai;
  }

  /// Jumlah tempat yang masih tersedia untuk peserta.
  int get kapasitasTersisa => _kapasitas;

  /// Jenis ruangan yang diimplementasikan oleh subclass.
  String get jenisRuang;

  /// Menambahkan fasilitas dengan pemeriksaan ID duplikat.
  void tambahFasilitas(Fasilitas fasilitas) {
    if (_fasilitas.any((item) => item.id == fasilitas.id)) {
      throw ArgumentError('Fasilitas dengan ID tersebut sudah ada.');
    }
    _fasilitas.add(fasilitas);
  }

  /// Daftar fasilitas ruangan yang tidak dapat diubah dari luar.
  List<Fasilitas> get daftarFasilitas => List.unmodifiable(_fasilitas);

  /// Memeriksa apakah ruangan memiliki fasilitas tertentu.
  bool memilikiFasilitas(String namaFasilitas) => _fasilitas.any(
        (item) => item.nama.toLowerCase() == namaFasilitas.toLowerCase(),
      );

  @override
  bool cocokUntukPeserta(int jumlahPeserta) =>
      jumlahPeserta > 0 && jumlahPeserta <= _kapasitas;

  /// Mengurutkan ruangan berdasarkan nama.
  @override
  int compareTo(Ruang other) => nama.compareTo(other.nama);

  @override
  String toString() =>
      '$jenisRuang | $id | $nama | Kapasitas: $_kapasitas orang';
}
