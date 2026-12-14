import 'package:peminjaman_ruang_fasilitas_kampus/aula.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/exceptions.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/fasilitas.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/jadwal.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/laboratorium.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/layanan_akademik.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/layanan_peminjaman.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/notifikasi.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/peminjam.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/peminjaman.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/registry.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/ruang.dart';
import 'package:peminjaman_ruang_fasilitas_kampus/ruang_kelas.dart';

int lulus = 0;
int gagal = 0;

void periksa(String nama, bool Function() pengujian) {
  try {
    if (!pengujian()) throw StateError('Hasil tidak sesuai harapan.');
    lulus++;
    print('LULUS: $nama');
  } catch (error) {
    gagal++;
    print('GAGAL: $nama -> $error');
  }
}

void main() async {
  final palsu = NotifikasiPalsu();
  final registry = Registry<Ruang>();
  final kelas = RuangKelas(id: 'R1', nama: 'Kelas A', kapasitas: 40);
  kelas.tambahFasilitas(Fasilitas(id: 'F1', nama: 'Proyektor'));
  final lab = Laboratorium(id: 'R2', nama: 'Lab', kapasitas: 20);
  final aula = Aula(id: 'R3', nama: 'Aula', kapasitas: 100);
  registry.tambah(kelas.id, kelas);
  registry.tambah(lab.id, lab);
  registry.tambah(aula.id, aula);
  final layanan = LayananPeminjaman(ruangan: registry, notifikasi: palsu);

  final besok = DateTime.now().add(const Duration(days: 2));
  Jadwal jadwal(int jam) => Jadwal(
        mulai: DateTime(besok.year, besok.month, besok.day, jam),
        selesai: DateTime(besok.year, besok.month, besok.day, jam + 1),
      );
  Peminjam mahasiswa = Peminjam(id: 'P1', nama: 'Ani', peran: 'mahasiswa');
  Peminjaman buat(String id,
          {String ruang = 'R1', Peminjam? orang, int peserta = 10}) =>
      layanan.ajukan(
        id: id,
        peminjam: orang ?? mahasiswa,
        idRuang: ruang,
        jadwal: jadwal(9),
        jumlahPeserta: peserta,
      );

  periksa(
      'Minimal tiga jenis ruangan dapat dibuat',
      () =>
          registry.jumlah == 3 &&
          kelas.jenisRuang == 'Ruang Kelas' &&
          lab.jenisRuang == 'Laboratorium' &&
          aula.jenisRuang == 'Aula');
  periksa('Kapasitas ruangan diperiksa', () => !kelas.cocokUntukPeserta(50));
  periksa('Setter kapasitas menolak nilai nol', () {
    try {
      kelas.kapasitas = 0;
      return false;
    } on ArgumentError {
      return true;
    }
  });
  periksa('Pencarian fasilitas berjalan',
      () => layanan.cariRuangDenganFasilitas('proyektor').length == 1);
  periksa('Peminjaman valid berhasil dibuat',
      () => buat('B1').status.name == 'menunggu');
  periksa('Peminjaman lab mahasiswa tanpa pendamping ditolak', () {
    try {
      buat('B2', ruang: 'R2');
      return false;
    } on AturanBisnisException {
      return true;
    }
  });
  periksa('Jumlah peserta melebihi kapasitas ditolak', () {
    try {
      buat('B3', peserta: 99);
      return false;
    } on AturanBisnisException {
      return true;
    }
  });
  periksa('Jadwal ruang yang sudah disetujui tidak boleh bentrok', () {
    layanan.setujui('B1');
    try {
      buat('B4');
      return false;
    } on AturanBisnisException {
      return true;
    }
  });
  periksa(
      'Notifikasi persetujuan tercatat', () => palsu.pesanTerkirim.isNotEmpty);
  periksa('Riwayat peminjam ditemukan', () => layanan.riwayat('P1').isNotEmpty);
  periksa('Data tidak ditemukan menghasilkan exception', () {
    try {
      registry.cariById('TIDAK-ADA');
      return false;
    } on StateError {
      return true;
    }
  });
  periksa('Peminjaman tidak boleh diajukan pada hari penggunaan', () {
    final hariIni = DateTime.now();
    final waktu = Jadwal(
      mulai: DateTime(hariIni.year, hariIni.month, hariIni.day, 20),
      selesai: DateTime(hariIni.year, hariIni.month, hariIni.day, 21),
    );
    try {
      layanan.ajukan(
        id: 'B5',
        peminjam: mahasiswa,
        idRuang: 'R3',
        jadwal: waktu,
        jumlahPeserta: 5,
      );
      return false;
    } on AturanBisnisException {
      return true;
    }
  });
  periksa('Maksimal dua fasilitas tambahan', () {
    try {
      layanan.ajukan(
        id: 'B6',
        peminjam: mahasiswa,
        idRuang: 'R3',
        jadwal: jadwal(13),
        jumlahPeserta: 5,
        fasilitasDipinjam: [
          Fasilitas(id: 'X1', nama: 'Kabel'),
          Fasilitas(id: 'X2', nama: 'Mikrofon'),
          Fasilitas(id: 'X3', nama: 'Tripod'),
        ],
      );
      return false;
    } on AturanBisnisException {
      return true;
    }
  });

  final akademik = LayananAkademik();
  final hasil = await akademik.periksaBanyak(registry.semua, jadwal(15));
  periksa('Pemeriksaan jadwal asinkron untuk banyak ruang',
      () => hasil.length == 3);

  print('\nRingkasan: $lulus lulus, $gagal gagal.');
  if (gagal > 0) throw StateError('Ada pengujian yang gagal.');
}
