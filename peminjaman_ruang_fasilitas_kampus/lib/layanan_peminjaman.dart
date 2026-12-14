import 'exceptions.dart';
import 'kemampuan.dart';
import 'jadwal.dart';
import 'fasilitas.dart';
import 'log_aktivitas.dart';
import 'peminjam.dart';
import 'peminjaman.dart';
import 'registry.dart';
import 'ruang.dart';

/// Layanan utama yang mengatur aturan dan proses peminjaman.
class LayananPeminjaman with LogAktivitas {
  final Registry<Ruang> _ruangan;
  final List<Peminjaman> _daftarPeminjaman = [];
  final PengirimNotifikasi _notifikasi;

  /// Dependency notifikasi diberikan melalui constructor.
  LayananPeminjaman({
    required Registry<Ruang> ruangan,
    required PengirimNotifikasi notifikasi,
  })  : _ruangan = ruangan,
        _notifikasi = notifikasi;

  /// Daftar permohonan yang tidak dapat diubah langsung.
  List<Peminjaman> get daftarPeminjaman => List.unmodifiable(_daftarPeminjaman);

  /// Mendaftarkan ruangan ke penyimpanan.
  void tambahRuang(Ruang ruang) => _ruangan.tambah(ruang.id, ruang);

  /// Mengajukan peminjaman setelah seluruh aturan diperiksa.
  Peminjaman ajukan({
    required String id,
    required Peminjam peminjam,
    required String idRuang,
    required Jadwal jadwal,
    required int jumlahPeserta,
    List<Fasilitas> fasilitasDipinjam = const [],
  }) {
    final ruang = _ruangan.cariById(idRuang);
    final sekarang = DateTime.now();
    final tanggalMulai =
        DateTime(jadwal.mulai.year, jadwal.mulai.month, jadwal.mulai.day);
    final tanggalSekarang =
        DateTime(sekarang.year, sekarang.month, sekarang.day);

    if (!tanggalMulai.isAfter(tanggalSekarang)) {
      throw AturanBisnisException(
        'Peminjaman harus diajukan sebelum hari penggunaan.',
        dataKegagalan: jadwal.mulai,
      );
    }
    if (!ruang.cocokUntukPeserta(jumlahPeserta)) {
      throw AturanBisnisException(
        'Jumlah peserta melebihi kapasitas atau tidak valid.',
        dataKegagalan: jumlahPeserta,
      );
    }
    if (ruang.jenisRuang == 'Laboratorium' &&
        !peminjam.bolehMeminjamLaboratorium) {
      throw AturanBisnisException(
        'Laboratorium hanya boleh dipinjam dosen atau mahasiswa didampingi dosen.',
        dataKegagalan: peminjam.id,
      );
    }

    final fasilitas = fasilitasDipinjam;
    if (fasilitas.length > 2) {
      throw AturanBisnisException(
        'Setiap orang maksimal meminjam dua barang/fasilitas sekaligus.',
        dataKegagalan: fasilitas.length,
      );
    }

    final bentrok = _daftarPeminjaman.any((item) =>
        item.ruang.id == idRuang &&
        item.status == StatusPeminjaman.disetujui &&
        item.jadwal.bertumpangDengan(jadwal));
    if (bentrok) {
      throw AturanBisnisException(
        'Jadwal ruangan bertumpang tindih dengan peminjaman yang disetujui.',
        dataKegagalan: idRuang,
      );
    }

    final permohonan = Peminjaman(
      id: id,
      peminjam: peminjam,
      ruang: ruang,
      jadwal: jadwal,
      jumlahPeserta: jumlahPeserta,
      fasilitasDipinjam: fasilitas,
    );
    _daftarPeminjaman.add(permohonan);
    permohonan.catat('Permohonan dibuat.');
    return permohonan;
  }

  /// Menyetujui permohonan dan mengirim pemberitahuan.
  void setujui(String id) {
    catat('Memproses persetujuan $id.');
    final item = _cariPeminjaman(id);
    item.ubahStatus(StatusPeminjaman.disetujui);
    _notifikasi.kirim(item.peminjam.nama, 'Peminjaman ${item.id} disetujui.');
  }

  /// Menolak permohonan dan mengirim pemberitahuan.
  void tolak(String id) {
    final item = _cariPeminjaman(id);
    item.ubahStatus(StatusPeminjaman.ditolak);
    _notifikasi.kirim(item.peminjam.nama, 'Peminjaman ${item.id} ditolak.');
  }

  /// Membatalkan permohonan sebelum waktu penggunaan dimulai.
  void batalkan(String id) {
    final item = _cariPeminjaman(id);
    if (item.jadwal.sudahDimulai) {
      throw AturanBisnisException(
        'Peminjaman tidak dapat dibatalkan setelah waktu penggunaan dimulai.',
        dataKegagalan: id,
      );
    }
    item.ubahStatus(StatusPeminjaman.dibatalkan);
  }

  Peminjaman _cariPeminjaman(String id) {
    return _daftarPeminjaman.firstWhere(
      (item) => item.id == id,
      orElse: () => throw DataTidakDitemukanException(
        'Peminjaman $id tidak ditemukan.',
        dataKegagalan: id,
      ),
    );
  }

  /// Mencari ruangan yang memiliki fasilitas tertentu.
  List<Ruang> cariRuangDenganFasilitas(String namaFasilitas) => _ruangan.semua
      .where((ruang) => ruang.memilikiFasilitas(namaFasilitas))
      .toList();

  /// Menampilkan riwayat peminjaman berdasarkan ID peminjam.
  List<Peminjaman> riwayat(String idPeminjam) => _daftarPeminjaman
      .where((item) => item.peminjam.id == idPeminjam)
      .toList();

  /// Menghitung jumlah penggunaan dan mengurutkan dari terbanyak.
  List<MapEntry<Ruang, int>> laporanPemakaian() {
    final jumlah = <String, int>{};
    for (final item in _daftarPeminjaman) {
      if (item.status == StatusPeminjaman.disetujui ||
          item.status == StatusPeminjaman.selesai) {
        jumlah.update(item.ruang.id, (nilai) => nilai + 1, ifAbsent: () => 1);
      }
    }
    final hasil = jumlah.entries
        .map((entry) => MapEntry(_ruangan.cariById(entry.key), entry.value))
        .toList();
    hasil.sort((a, b) => b.value.compareTo(a.value));
    return hasil;
  }

  /// Mengembalikan ruangan yang tidak memiliki jadwal bentrok.
  List<Ruang> cariTersedia(Jadwal jadwal, int jumlahPeserta) =>
      _ruangan.semua.where((ruang) {
        final kapasitasCukup = ruang.cocokUntukPeserta(jumlahPeserta);
        final tidakBentrok = !_daftarPeminjaman.any((item) =>
            item.ruang.id == ruang.id &&
            item.status == StatusPeminjaman.disetujui &&
            item.jadwal.bertumpangDengan(jadwal));
        return kapasitasCukup && tidakBentrok;
      }).toList();
}
