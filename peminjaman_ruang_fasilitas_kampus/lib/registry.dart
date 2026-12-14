/// Penyimpanan generik untuk objek yang dapat diurutkan.
class Registry<T extends Comparable<T>> {
  final Map<String, T> _data = {};

  /// Menambahkan data dengan kunci unik.
  void tambah(String id, T item) {
    if (id.trim().isEmpty) throw ArgumentError('ID tidak boleh kosong.');
    if (_data.containsKey(id)) throw StateError('ID $id sudah digunakan.');
    _data[id] = item;
  }

  /// Mengambil data berdasarkan kunci Map.
  T cariById(String id) {
    final item = _data[id];
    if (item == null) throw StateError('Data dengan ID $id tidak ditemukan.');
    return item;
  }

  /// Mengembalikan seluruh data.
  List<T> get semua => List.unmodifiable(_data.values);

  /// Jumlah data tersimpan.
  int get jumlah => _data.length;

  /// Mengurutkan data menggunakan Comparable.
  List<T> urutkan() {
    final hasil = _data.values.toList();
    hasil.sort();
    return hasil;
  }

  /// Memilih data sesuai kondisi.
  List<T> filter(bool Function(T) kondisi) =>
      _data.values.where(kondisi).toList();

  /// Mengambil seluruh pasangan ID dan data.
  Map<String, T> get sebagaiMap => Map.unmodifiable(_data);
}
