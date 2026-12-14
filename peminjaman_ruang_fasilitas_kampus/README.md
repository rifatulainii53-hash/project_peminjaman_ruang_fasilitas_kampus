# Sistem Peminjaman Ruang dan Fasilitas Kampus

## Deskripsi dan tujuan
Aplikasi konsol berbasis Dart ini membantu mengelola peminjaman ruang kelas, laboratorium, dan aula. Program mencatat permohonan, memeriksa aturan peminjaman, memproses persetujuan, mencari ruangan berdasarkan fasilitas, menampilkan riwayat, dan membuat laporan pemakaian.

## Cara menjalankan
Pastikan Dart SDK sudah terpasang. Dari folder utama project:

```bash
dart pub get
dart run lib/main.dart
```

Menjalankan pengujian:

```bash
dart run uji/uji_project.dart
```

Memeriksa analisis dan format:

```bash
dart analyze
dart format .
```

## Aturan bisnis wajib
1. Dua peminjaman yang disetujui pada ruangan sama tidak boleh bertumpang waktu. Diimplementasikan pada `LayananPeminjaman.ajukan`.
2. Jumlah peserta tidak boleh melebihi kapasitas ruangan. Diimplementasikan melalui `Ruang.cocokUntukPeserta` dan `LayananPeminjaman.ajukan`.
3. Laboratorium hanya dapat dipinjam dosen atau mahasiswa yang didampingi dosen. Diimplementasikan pada `Peminjam.bolehMeminjamLaboratorium` dan `LayananPeminjaman.ajukan`.

## Tiga aturan tambahan kelompok
1. Pengajuan harus dilakukan sebelum tanggal penggunaan, bukan pada hari yang sama. `LayananPeminjaman.ajukan`.
2. Setiap orang maksimal meminjam dua barang/fasilitas tambahan dalam satu permohonan. `LayananPeminjaman.ajukan`.
3. Peminjaman tidak dapat dibatalkan setelah waktu penggunaan dimulai. `LayananPeminjaman.batalkan`.

## Fitur khas kelompok
- Riwayat peminjaman berdasarkan identitas pengguna: `LayananPeminjaman.riwayat`.
- Pencarian ruangan berdasarkan fasilitas: `LayananPeminjaman.cariRuangDenganFasilitas`.

## Konsep OOP dan peta konsep ke kode

| Konsep | Lokasi | Alasan penggunaan |
|---|---|---|
| Kelas dan objek | `ruang.dart`, `peminjaman.dart`, `peminjam.dart`, dan lainnya | Memisahkan data serta perilaku setiap bagian sistem. |
| Dua named constructor | `Ruang.baru`, `Ruang.standar` | Ruang dapat dibuat dengan kapasitas khusus atau kapasitas bawaan. |
| Enkapsulasi | `_nama`, `_kapasitas` pada `Ruang`; `_status` pada `Peminjaman` | Perubahan data penting harus melewati validasi. |
| Getter terhitung dan setter tervalidasi | `Ruang.kapasitasTersisa`, setter `nama` dan `kapasitas` | Menyediakan informasi dan menjaga nilai tetap masuk akal. |
| Pewarisan dan abstract class | `Ruang`, `RuangKelas`, `Laboratorium`, `Aula` | Semua ruang memiliki data umum tetapi jenisnya berbeda. |
| Interface | `BisaDipesan`, `PengirimNotifikasi`, `MemilikiIdentitas` | Kontrak kemampuan dipakai hanya oleh kelas yang memerlukannya. |
| Mixin | `LogAktivitas` pada `Peminjaman` | Catatan aktivitas dapat dipakai ulang tanpa pewarisan tambahan. |
| Polimorfisme | `List<Ruang>` pada `Registry` dan laporan | Semua subclass dapat diproses melalui tipe dasar `Ruang`. |
| Generic dan Map | `Registry<T extends Comparable<T>>` | Menyimpan berbagai tipe terurut dengan pencarian berdasarkan ID. |
| Collection operations | `where`, `map`, `toList`, `sort`, `any` | Memfilter fasilitas, riwayat, ketersediaan, dan laporan. |
| Exception | `exceptions.dart` | Kesalahan aturan bisnis dan data tidak ditemukan dapat dibedakan. |
| Dependency injection | Constructor `LayananPeminjaman` | Layanan tidak bergantung langsung pada satu implementasi notifikasi. |
| Async dan Stream | `layanan_akademik.dart` | Simulasi pemeriksaan beberapa jadwal sekaligus dan aliran hasil. |

## Diagram kelas

```mermaid
classDiagram
  class Ruang {
    <<abstract>>
    -String _nama
    -int _kapasitas
    +cocokUntukPeserta(int) bool
    +jenisRuang String
  }
  class RuangKelas
  class Laboratorium
  class Aula
  Ruang <|-- RuangKelas
  Ruang <|-- Laboratorium
  Ruang <|-- Aula
  class BisaDipesan {
    <<interface>>
  }
  BisaDipesan <|.. Ruang
  class PengirimNotifikasi {
    <<interface>>
  }
  class NotifikasiKonsol
  class NotifikasiPalsu
  PengirimNotifikasi <|.. NotifikasiKonsol
  PengirimNotifikasi <|.. NotifikasiPalsu
  class Peminjaman
  class Peminjam
  class Jadwal
  class Fasilitas
  Peminjaman --> Peminjam
  Peminjaman --> Ruang
  Peminjaman --> Jadwal
  Ruang o-- Fasilitas
  class LogAktivitas {
    <<mixin>>
  }
  Peminjaman ..> LogAktivitas : with
  class LayananPeminjaman
  LayananPeminjaman --> PengirimNotifikasi
  LayananPeminjaman --> Peminjaman
  class Registry
  LayananPeminjaman --> Registry
```

## Pembagian tugas
Isi bagian ini berdasarkan pembagian kerja kelompok yang sebenarnya.

| Anggota | Tanggung jawab |
|---|---|
| [Nama anggota 1] | [File/fitur yang dikerjakan] |
| [Nama anggota 2] | [File/fitur yang dikerjakan] |
| [Nama anggota 3] | [File/fitur yang dikerjakan] |

## Catatan
Sesuaikan data anggota, pembagian tugas, dan dokumentasi berdasarkan pekerjaan nyata kelompok. Jangan membuat riwayat commit atau catatan penggunaan AI yang tidak benar.
