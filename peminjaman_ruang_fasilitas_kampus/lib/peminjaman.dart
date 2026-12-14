import 'jadwal.dart';
import 'peminjam.dart';
import 'ruang.dart';
import 'fasilitas.dart';
import 'log_aktivitas.dart';

/// Status yang dimiliki permohonan peminjaman.
enum StatusPeminjaman { menunggu, disetujui, ditolak, dibatalkan, selesai }

/// Satu permohonan penggunaan ruang dan fasilitas.
class Peminjaman with LogAktivitas {
  /// Kode permohonan.
  final String id;

  /// Orang yang mengajukan.
  final Peminjam peminjam;

  /// Ruangan yang diminta.
  final Ruang ruang;

  /// Jadwal penggunaan.
  final Jadwal jadwal;

  /// Jumlah peserta.
  final int jumlahPeserta;

  /// Barang/fasilitas tambahan yang dipinjam bersamaan.
  final List<Fasilitas> fasilitasDipinjam;

  StatusPeminjaman _status = StatusPeminjaman.menunggu;

  /// Membuat permohonan peminjaman.
  Peminjaman({
    required this.id,
    required this.peminjam,
    required this.ruang,
    required this.jadwal,
    required this.jumlahPeserta,
    List<Fasilitas> fasilitasDipinjam = const [],
  }) : fasilitasDipinjam = List.unmodifiable(fasilitasDipinjam) {
    if (id.trim().isEmpty) throw ArgumentError('ID peminjaman wajib diisi.');
    if (jumlahPeserta <= 0) {
      throw ArgumentError('Jumlah peserta harus lebih dari nol.');
    }
  }

  /// Status terkini permohonan.
  StatusPeminjaman get status => _status;

  /// Mengubah status melalui method yang memeriksa transisi.
  void ubahStatus(StatusPeminjaman statusBaru) {
    final boleh = _status == StatusPeminjaman.menunggu &&
        (statusBaru == StatusPeminjaman.disetujui ||
            statusBaru == StatusPeminjaman.ditolak ||
            statusBaru == StatusPeminjaman.dibatalkan);
    final bolehSelesai = _status == StatusPeminjaman.disetujui &&
        statusBaru == StatusPeminjaman.selesai;
    if (!boleh && !bolehSelesai) {
      throw StateError('Perubahan status peminjaman tidak diperbolehkan.');
    }
    _status = statusBaru;
    catat('Status berubah menjadi ${statusBaru.name}.');
  }

  @override
  String toString() =>
      '$id | ${peminjam.nama} | ${ruang.nama} | ${jadwal.mulai} | ${status.name}';
}
