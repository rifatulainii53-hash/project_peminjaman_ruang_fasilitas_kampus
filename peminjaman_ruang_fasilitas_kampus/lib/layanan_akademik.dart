import 'dart:async';

import 'exceptions.dart';
import 'jadwal.dart';
import 'ruang.dart';

/// Simulasi pemeriksaan jadwal kuliah dari sistem akademik.
class LayananAkademik {
  /// Memeriksa satu ruangan secara asynchronous.
  Future<bool> tersedia(Ruang ruang, Jadwal jadwal) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (ruang.nama.toLowerCase().contains('offline')) {
      throw LayananAkademikException(
        'Simulasi layanan akademik gagal untuk ${ruang.nama}.',
        dataKegagalan: ruang.id,
      );
    }
    return true;
  }

  /// Memeriksa beberapa ruangan secara bersamaan dan membatasi waktu tunggu.
  Future<Map<String, bool>> periksaBanyak(
    List<Ruang> ruangan,
    Jadwal jadwal,
  ) async {
    try {
      final hasil = await Future.wait(
        ruangan.map((ruang) async => MapEntry(
              ruang.id,
              await tersedia(ruang, jadwal),
            )),
      ).timeout(const Duration(seconds: 3));
      return Map.fromEntries(hasil);
    } on TimeoutException {
      throw LayananAkademikException(
          'Pemeriksaan jadwal melewati batas waktu.');
    }
  }

  /// Menghasilkan pembaruan status pemeriksaan secara bertahap.
  Stream<String> aliranPemeriksaan(List<Ruang> ruangan) async* {
    for (final ruang in ruangan) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      yield 'Jadwal ${ruang.nama} selesai diperiksa.';
    }
  }
}
