import 'peminjaman.dart';

class LaporanPeminjaman {
  final List<Peminjaman> daftarTransaksi;

  LaporanPeminjaman(this.daftarTransaksi);

  int hitungTotalTransaksi() => daftarTransaksi.length;

  void cetakRingkasan() {
    print('=== RINGKASAN LAPORAN PEMINJAMAN ===');
    print('Total Transaksi Tercatat : ${hitungTotalTransaksi()}');
  }
}
