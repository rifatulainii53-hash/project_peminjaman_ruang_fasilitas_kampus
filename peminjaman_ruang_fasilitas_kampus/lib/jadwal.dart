/// Rentang waktu penggunaan ruangan.
class Jadwal {
  /// Waktu mulai penggunaan.
  final DateTime mulai;

  /// Waktu selesai penggunaan.
  final DateTime selesai;

  /// Membuat jadwal dan memastikan rentang waktunya valid.
  Jadwal({required this.mulai, required this.selesai}) {
    if (!selesai.isAfter(mulai)) {
      throw ArgumentError('Waktu selesai harus setelah waktu mulai.');
    }
  }

  /// Memeriksa apakah dua jadwal saling bertumpang tindih.
  bool bertumpangDengan(Jadwal lain) =>
      mulai.isBefore(lain.selesai) && lain.mulai.isBefore(selesai);

  /// Memeriksa apakah waktu penggunaan sudah dimulai.
  bool get sudahDimulai => !DateTime.now().isBefore(mulai);

  @override
  String toString() => '${mulai.toString()} sampai ${selesai.toString()}';
}
