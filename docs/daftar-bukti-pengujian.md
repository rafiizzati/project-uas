# Daftar Bukti Pengujian Aplikasi Ingetin

Dokumentasi ini berisi bukti pengujian aplikasi Ingetin yang dilakukan secara otomatis dan manual.

## 1. Pengujian Otomatis
- `bukti-pengujian/hasil-analyze.txt`: hasil pemeriksaan kode menggunakan Flutter Analyze.
- `bukti-pengujian/hasil-test.txt`: hasil pengujian otomatis menggunakan Flutter Test.

## 2. Pengujian Fitur

| Folder | Bukti yang Disimpan |
|---|---|
| `01-crud-mata-kuliah` | Tambah, edit, hapus, dan validasi mata kuliah. |
| `02-crud-tugas` | Tambah, edit, lihat detail, ubah status, dan hapus tugas. |
| `03-pencarian-filter` | Pencarian tugas dan filter berdasarkan mata kuliah maupun status. |
| `04-dashboard` | Ringkasan jumlah tugas, tugas selesai, dan tugas belum selesai. |
| `05-mode-offline` | Aplikasi tetap dapat membaca dan mengelola data tanpa koneksi internet. |

## 3. Kesimpulan

Berdasarkan pengujian yang telah dilakukan, fitur utama aplikasi Ingetin berjalan sesuai dengan kebutuhan. Aplikasi dapat mengelola data mata kuliah dan tugas menggunakan SQLite serta tetap berfungsi tanpa koneksi internet.