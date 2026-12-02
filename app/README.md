# Simpul Kampus

Prototipe aplikasi mobile kampus terpadu untuk akademik, kelas, perpustakaan, dan berita.
Bukan aplikasi resmi kampus mana pun. Seluruh data adalah data fiktif.

## Fitur
- Akademik: login, dasbor Beranda, KRS dengan deteksi bentrok, KHS, riwayat IPS dan IPK, pelacak kelulusan, simulasi IP target
- Kelas: pengumuman, tugas, pengumpulan berkas (PDF atau Word), tautan rapat
- Sisi dosen: membuat pengumuman dan tugas (dengan lampiran), melihat dan mengunduh berkas pengumpul
- Notifikasi dalam aplikasi dengan filter per kelas
- Keuangan, perpustakaan (pinjam, denda, kartu QR), dan berita kampus

## Teknologi
Flutter 3.47 dan Dart 3.13, Material 3, go_router, REST API PHP 8 dengan PDO, MySQL, autentikasi token Bearer.

## Struktur
- app: aplikasi Flutter
- api: REST API PHP
- api/sql: skrip basis data
- uji: skrip uji API otomatis

## Menjalankan
Prasyarat: Flutter SDK 3.47 atau lebih baru, XAMPP (Apache, MySQL, PHP 8), dan Chrome atau perangkat Android.

1. Jalankan Apache dan MySQL dari XAMPP.
2. Di phpMyAdmin, buat basis data `simpul_kampus` (utf8mb4), lalu impor skrip dari `api/sql` dengan urutan: skema, data dasar, `data_rekayasa.sql`, terakhir skrip KRS dan nilai. Urutan ini penting karena skrip belakangan bergantung pada data sebelumnya.
3. Salin folder `api` ke `htdocs/simpul_kampus/api`. Salin `koneksi.contoh.php` menjadi `koneksi.php`, lalu isi kredensial MySQL Anda.
4. Dari folder `app`:
   ```
   flutter pub get
   flutter run -d chrome --dart-define=API_URL=http://localhost/simpul_kampus/api
   ```
   Emulator Android memakai `http://10.0.2.2/simpul_kampus/api`. Ponsel asli memakai alamat IP laptop pada Wi-Fi yang sama, dan port 80 harus diizinkan di firewall.

## Pengujian
Jalankan `flutter test --coverage` dari folder `app`, dan `bash uji/uji_api.sh` (Git Bash) dari folder induk.

Hasil:
- 60 dari 60 unit test dan widget test lulus
- `flutter analyze` tanpa isu
- Cakupan baris 28,8%
- 38 dari 38 pemeriksaan uji API lulus
- Integration test belum dijalankan

## Unduh
Lihat halaman Releases. Berkas yang tersedia adalah APK **debug** arsitektur arm64-v8a. Alamat server tertanam saat build, yaitu alamat laptop pengembang, sehingga APK ini hanya berfungsi bila server lokal menyala dan ponsel berada pada Wi-Fi yang sama. Untuk server lain, bangun ulang dengan `--dart-define=API_URL=...`.

SHA-256: `A35ACF3728F11EE60ACB8A4C24DFD5DBD54DFED6C6D7CE4EA3C78BD2C5441192`

## Keterbatasan
- Seluruh data fiktif, dan aturan kelulusan serta target SKS hanya contoh. Kurikulum data tambahan hanya berisi sekitar 32 SKS, sehingga pelacak kelulusan tidak mendekati target.
- Belum ada evaluasi pengguna. Kemudahan penggunaan dan efisiensi waktu tidak diukur.
- Notifikasi hanya muncul saat aplikasi terbuka, dengan jeda sampai 30 detik, karena belum memakai Firebase Cloud Messaging.
- Kartu anggota perpustakaan memuat kode QR statis berisi NIM, sehingga bisa difoto dan disalahgunakan.
- Pengembalian buku lewat aplikasi masih simulasi, dan denda dihitung per hari kalender.
- Unggah berkas hanya menerima PDF dan Word. Perilaku membuka berkas di ponsel belum diuji pada perangkat asli.
- Cakupan tes 28,8%: layar Kelas, KHS, Kelulusan, Keuangan, Kalender, dan Berita belum tersentuh tes.
- Pengujian memakai build debug, server lokal, dan HTTP. Performa di perangkat belum diukur.