import 'kemampuan.dart';

/// Notifikasi melalui keluaran konsol.
class NotifikasiKonsol implements PengirimNotifikasi {
  @override
  void kirim(String penerima, String pesan) {
    print('Notifikasi untuk $penerima: $pesan');
  }
}

/// Implementasi pengujian yang menyimpan pesan tanpa mengirim sungguhan.
class NotifikasiPalsu implements PengirimNotifikasi {
  final List<String> pesanTerkirim = [];

  @override
  void kirim(String penerima, String pesan) {
    pesanTerkirim.add('$penerima: $pesan');
  }
}
