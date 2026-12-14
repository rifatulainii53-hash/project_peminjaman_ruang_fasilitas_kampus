class InventarisPeralatan {
  final String kodeAlat;
  final String namaAlat;
  int jumlahTersedia;

  InventarisPeralatan({
    required this.kodeAlat,
    required this.namaAlat,
    required this.jumlahTersedia,
  });

  bool pinjamAlat(int jumlah) {
    if (jumlah > 0 && jumlah <= jumlahTersedia) {
      jumlahTersedia -= jumlah;
      return true;
    }
    return false;
  }

  void kembalikanAlat(int jumlah) {
    if (jumlah > 0) {
      jumlahTersedia += jumlah;
    }
  }

  String infoAlat() => '[$kodeAlat] $namaAlat (Tersedia: $jumlahTersedia)';
}
