# CariIkan 2017

Aplikasi Flutter untuk memantau aktivitas kapal ikan berbendera Indonesia (penangkapan, pertemuan kapal, kunjungan pelabuhan) dari data [Global Fishing Watch](https://globalfishingwatch.org).

Tugas Proyek Akhir Aplikasi Mobile (DIF61144) & Praktikum Aplikasi Mobile (DIF61145), Universitas Andalas.
Achmad Abidy R · NIM 2411532017

## Fitur

- Login, daftar, dan logout dengan Firebase Authentication
- Beranda: aktivitas 30 hari terakhir, filter jenis, tarik untuk muat ulang, gulir tanpa batas
- Terdekat: aktivitas di sekitar lokasi HP, diurutkan dari yang paling dekat (radius 50/100/200 km)
- Cari kapal berdasarkan nama, MMSI, atau IMO (dengan debounce)
- Detail aktivitas dengan peta OpenStreetMap dan animasi Hero
- Kapal pantauan di SQLite: simpan dengan catatan, geser untuk hapus, tekan lama untuk ubah catatan
- Profil: mode gelap dan rentang data, disimpan dengan shared_preferences

## Menjalankan

Butuh Flutter stable 3.50 atau lebih baru (proyek memakai `package:material_ui`).

```bash
flutter pub get
flutterfire configure          # sekali, untuk proyek Firebase milikmu
copy env.example.json env.json   # lalu isi token Global Fishing Watch
flutter run --dart-define-from-file=env.json
```

Langkah lengkap ada di [docs/PANDUAN.md](docs/PANDUAN.md).

## Test

```bash
flutter analyze
flutter test
```

## Atribusi

Powered by Global Fishing Watch (CC BY-NC 4.0). Peta © OpenStreetMap contributors. Bendera dari flagcdn.com. Font Plus Jakarta Sans (SIL Open Font License, lihat `assets/fonts/OFL.txt`).
