# Aplikasi Katalog Buku - Ujian Praktikum Pemrograman Mobile

Aplikasi Flutter untuk mencatat dan mengelola koleksi buku (yang dimiliki atau ingin dibaca) yang terintegrasi dengan REST API, Location Based Service (LBS), Local Storage JSON, dan Multi-Bahasa (i18n ID/EN).

## Identitas Mahasiswa
- **Nama Lengkap**: Aisyah
- **NIM**: 345
- **Kategori NIM**: NIM Ganjil
- **Kelas**: Pemrograman Mobile
- **Paket Soal**: Ujian Praktikum Pemrograman Mobile

---

## Ketentuan Desain & Fitur (NIM Ganjil)
1. **Warna Tema Primer**: Hijau / Teal (`Colors.teal`)
2. **Layout Katalog Utama**: `ListView` (NIM Ganjil)
3. **Bahasa Awal**: Bahasa Indonesia (`id`), mendukung switch ke Bahasa Inggris (`en`)
4. **userId REST API & Title**: Menggunakan NIM `345`

---

## 5 Halaman Inti Aplikasi
1. **Halaman Splash / Onboarding**: Menampilkan identitas mahasiswa (Aisyah - NIM 345) dan tombol masuk aplikasi.
2. **Halaman Utama Katalog Buku**: Menampilkan daftar buku dalam bentuk `ListView` 1 kolom lengkap dengan status baca, koordinat lokasi, dan tombol hapus.
3. **Halaman Tambah Buku Baru**: Form input judul & penulis disertai tombol ambil titik koordinat LBS (dengan fallback lokasi kampus).
4. **Halaman Detail Buku**: Menampilkan detail lengkap buku, koordinat LBS, dan tombol toggle status baca (*Sudah Dibaca* / *Belum Dibaca*).
5. **Halaman Ringkasan & Pengaturan**: Menampilkan statistik jumlah buku (Sudah Dibaca vs Belum Dibaca), switch Dark/Light Mode, switch Bahasa (ID/EN), dan profil mahasiswa.

---

## Bukti Pengujian Unit Test & Widget Test (`flutter test`)

```text
00:07 +5: All tests passed!
```

### Skenario Pengujian:
1. `test/book_model_test.dart`:
   - Testing konversi `Book.fromJson` dan penanganan nilai default.
2. `test/book_logic_test.dart`:
   - Testing perubahan status `isRead` (false ke true) dan perhitungan statistik buku yang sudah dibaca.
3. `test/widget_test.dart`:
   - Testing keberadaan NIM 345 pada AppBar dan keberadaan tombol Tambah Buku pada katalog utama.

---

## Cara Menjalankan Aplikasi
1. Jalankan `flutter pub get`
2. Jalankan pengujian: `flutter test`
3. Jalankan aplikasi: `flutter run`
4. Build Release APK: `flutter build apk --release`
