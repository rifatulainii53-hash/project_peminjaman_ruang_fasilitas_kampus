import 'dart:io';

import 'aula.dart';
import 'exceptions.dart';
import 'fasilitas.dart';
import 'jadwal.dart';
import 'laboratorium.dart';
import 'layanan_akademik.dart';
import 'layanan_peminjaman.dart';
import 'notifikasi.dart';
import 'peminjam.dart';
import 'registry.dart';
import 'ruang.dart';
import 'ruang_kelas.dart';

void main() async {
  final registry = Registry<Ruang>();
  final layanan = LayananPeminjaman(
    ruangan: registry,
    notifikasi: NotifikasiKonsol(),
  );

  final kelas = RuangKelas(id: 'R-001', nama: 'Kelas A', kapasitas: 40);
  kelas.tambahFasilitas(Fasilitas(id: 'F-001', nama: 'Proyektor'));
  kelas.tambahFasilitas(Fasilitas(id: 'F-002', nama: 'Komputer'));
  final lab = Laboratorium(id: 'R-002', nama: 'Lab Komputer', kapasitas: 30);
  lab.tambahFasilitas(Fasilitas(id: 'F-003', nama: 'Komputer'));
  final aula = Aula(id: 'R-003', nama: 'Aula Kampus', kapasitas: 150);
  aula.tambahFasilitas(Fasilitas(id: 'F-004', nama: 'Pengeras Suara'));

  layanan.tambahRuang(kelas);
  layanan.tambahRuang(lab);
  layanan.tambahRuang(aula);

  final akademik = LayananAkademik();
  while (true) {
    print('\n=== SISTEM PEMINJAMAN RUANG DAN FASILITAS KAMPUS ===');
    print('1. Lihat daftar ruangan');
    print('2. Ajukan peminjaman');
    print('3. Setujui peminjaman');
    print('4. Cari ruangan berdasarkan fasilitas');
    print('5. Lihat riwayat peminjam');
    print('6. Laporan pemakaian ruangan');
    print('7. Periksa jadwal akademik (asinkron)');
    print('0. Keluar');
    stdout.write('Pilih menu: ');
    final pilihan = stdin.readLineSync();

    try {
      switch (pilihan) {
        case '1':
          for (final ruang in registry.urutkan()) {
            print('$ruang | Fasilitas: ${ruang.daftarFasilitas.join(', ')}');
          }
          break;
        case '2':
          stdout.write('ID peminjaman: ');
          final id = stdin.readLineSync()!;
          stdout.write('ID peminjam: ');
          final idPeminjam = stdin.readLineSync()!;
          stdout.write('Nama peminjam: ');
          final nama = stdin.readLineSync()!;
          stdout.write('Peran (mahasiswa/dosen): ');
          final peran = stdin.readLineSync()!;
          stdout.write('Didampingi dosen? (y/n): ');
          final didampingi = stdin.readLineSync()?.toLowerCase() == 'y';
          stdout.write('ID ruangan (R-001/R-002/R-003): ');
          final idRuang = stdin.readLineSync()!;
          stdout.write('Jumlah peserta: ');
          final peserta = int.parse(stdin.readLineSync()!);
          stdout.write('Tanggal penggunaan (YYYY-MM-DD): ');
          final tanggal = DateTime.parse(stdin.readLineSync()!);
          stdout.write('Jam mulai (0-23): ');
          final jamMulai = int.parse(stdin.readLineSync()!);
          stdout.write('Jam selesai (1-24): ');
          final jamSelesai = int.parse(stdin.readLineSync()!);
          final jadwal = Jadwal(
            mulai: DateTime(tanggal.year, tanggal.month, tanggal.day, jamMulai),
            selesai:
                DateTime(tanggal.year, tanggal.month, tanggal.day, jamSelesai),
          );
          final permohonan = layanan.ajukan(
            id: id,
            peminjam: Peminjam(
              id: idPeminjam,
              nama: nama,
              peran: peran,
              didampingiDosen: didampingi,
            ),
            idRuang: idRuang,
            jadwal: jadwal,
            jumlahPeserta: peserta,
          );
          print('Permohonan berhasil dibuat: $permohonan');
          break;
        case '3':
          stdout.write('Masukkan ID peminjaman: ');
          layanan.setujui(stdin.readLineSync()!);
          print('Permohonan berhasil disetujui.');
          break;
        case '4':
          stdout.write('Nama fasilitas (Proyektor/Komputer/Pengeras Suara): ');
          final nama = stdin.readLineSync()!;
          final hasil = layanan.cariRuangDenganFasilitas(nama);
          if (hasil.isEmpty) {
            print('Tidak ada ruangan dengan fasilitas tersebut.');
          } else {
            for (final ruang in hasil) {
              print(ruang);
            }
          }
          break;
        case '5':
          stdout.write('ID peminjam: ');
          final hasil = layanan.riwayat(stdin.readLineSync()!);
          for (final item in hasil) {
            print(item);
          }
          if (hasil.isEmpty) print('Riwayat belum tersedia.');
          break;
        case '6':
          for (final item in layanan.laporanPemakaian()) {
            print('${item.key.nama}: ${item.value} kali');
          }
          break;
        case '7':
          final jadwal = Jadwal(
            mulai: DateTime.now().add(const Duration(days: 2)),
            selesai: DateTime.now().add(const Duration(days: 2, hours: 1)),
          );
          try {
            final hasil = await akademik.periksaBanyak(registry.semua, jadwal);
            print('Hasil pemeriksaan jadwal: $hasil');
          } catch (error) {
            print('Pemeriksaan tambahan gagal: $error');
            print('Menu utama tetap dapat digunakan.');
          }
          await for (final pesan
              in akademik.aliranPemeriksaan(registry.semua)) {
            print(pesan);
          }
          break;
        case '0':
          print('Terima kasih telah menggunakan aplikasi.');
          return;
        default:
          print('Pilihan tidak dikenal.');
      }
    } on AplikasiException catch (error) {
      print('Gagal: $error');
    } catch (error) {
      print('Terjadi kesalahan input: $error');
    }
  }
}
