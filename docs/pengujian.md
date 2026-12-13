# Dokumentasi Pengujian Aplikasi Ingetin

## 1. Pengujian Fitur Mata Kuliah

Pengujian dilakukan untuk memastikan fitur pengelolaan mata kuliah berjalan dengan baik.

| No. | Skenario Pengujian | Hasil |
| 1 | Menambahkan mata kuliah | Berhasil |
| 2 | Mengubah data mata kuliah | Berhasil |
| 3 | Menghapus mata kuliah | Berhasil |
| 4 | Validasi nama mata kuliah kosong | Berhasil |
| 5 | Membatalkan penghapusan mata kuliah | Berhasil |

## 2. Pengujian Fitur Tugas

| No. | Skenario Pengujian | Hasil |
| 1 | Menambahkan tugas | Berhasil |
| 2 | Mengubah data tugas | Berhasil |
| 3 | Menghapus tugas | Berhasil |
| 4 | Melihat detail tugas | Berhasil |
| 5 | Mengubah status tugas | Berhasil |
| 6 | Membatalkan penghapusan tugas | Berhasil |

## 3. Pengujian Pencarian dan Filter

| No. | Skenario Pengujian | Hasil |
| 1 | Mencari tugas berdasarkan kata kunci | Berhasil |
| 2 | Filter berdasarkan mata kuliah | Berhasil |
| 3 | Filter berdasarkan status tugas | Berhasil |

## 4. Pengujian Penyimpanan Data

| No. | Skenario Pengujian | Hasil |
| 1 | Data tetap tersimpan setelah aplikasi ditutup | Berhasil |
| 2 | Membuka kembali aplikasi dan memuat data | Berhasil |
| 3 | Menambahkan tugas saat mode pesawat aktif | Berhasil |

## 5. Pengujian Otomatis

Pengujian otomatis dilakukan menggunakan Flutter Test.

Perintah yang digunakan:

```bash
flutter test
```

Hasil pengujian: seluruh 13 pengujian otomatis berhasil dijalankan.

## 6. Analisis Kode

Pemeriksaan kode dilakukan menggunakan perintah:

```bash
flutter analyze
```

Hasil pemeriksaan: tidak ditemukan masalah pada kode.

## Kesimpulan

Berdasarkan pengujian yang telah dilakukan, fitur utama aplikasi Ingetin berjalan sesuai dengan kebutuhan. Pengelolaan mata kuliah, pengelolaan tugas, pencarian, filter, dashboard, serta penyimpanan data lokal dapat digunakan dengan baik. Aplikasi juga dapat menjalankan fitur utamanya tanpa koneksi internet.
