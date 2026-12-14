/// Data fasilitas yang tersedia di ruangan atau dapat dipinjam.
class Fasilitas {
  /// Kode unik fasilitas.
  final String id;

  /// Nama fasilitas.
  final String nama;

  /// Keterangan fasilitas.
  final String deskripsi;

  /// Membuat fasilitas baru.
  Fasilitas({
    required this.id,
    required this.nama,
    this.deskripsi = 'Tidak ada deskripsi',
  }) {
    if (id.trim().isEmpty || nama.trim().isEmpty) {
      throw ArgumentError('ID dan nama fasilitas wajib diisi.');
    }
  }

  @override
  String toString() => '$nama ($id)';
}
