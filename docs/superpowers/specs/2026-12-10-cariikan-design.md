# Desain CariIkan 2017

Tanggal: 10 Desember 2026
Pemilik: Achmad Abidy R (NIM 2411532017)
Konteks: Tugas Proyek Akhir Aplikasi Mobile (DIF61144) dan Praktikum Aplikasi Mobile (DIF61145), Universitas Andalas.
Mockup layar: kanvas "Desain aplikasi CariIkan" (7 layar).

## 1. Maksud

Aplikasi Flutter untuk memantau aktivitas kapal ikan berbendera Indonesia dari data Global Fishing Watch (GFW): penangkapan, pertemuan kapal, dan kunjungan pelabuhan. Pengguna bisa melihat aktivitas terbaru, aktivitas di dekat lokasinya, mencari kapal, dan menyimpan kapal ke daftar pantauan pribadi beserta catatan.

Tujuan utamanya lulus ujian lisan: aplikasi memenuhi W1–W10, berjalan lancar di skenario demo, dan setiap file cukup sederhana untuk dijelaskan pemiliknya tanpa bantuan.

## 2. Sasaran, bukan sasaran, anti-sasaran

Sasaran:
- Memenuhi W1–W10 persis seperti kriteria minimal di dokumen tugas.
- Skenario demo berjalan kurang dari 4 menit: login, daftar dari API, detail (Hero), simpan ke lokal, tutup-buka aplikasi, error state saat internet mati, logout.
- Bonus: pencarian kapal dengan debounce dan infinite scroll dari API.

Bukan sasaran:
- Peta interaktif penuh (cukup satu petak peta OSM statis dengan penanda).
- Sinkronisasi Firestore, integration test, tata letak tablet.

Anti-sasaran (gagal walau secara teknis jalan):
- Kode yang terlalu pintar atau berlapis sehingga pemilik tidak bisa menjelaskannya di sesi penelusuran kode. Pilih pola yang diajarkan di kelas: `ChangeNotifier`, `http`, `sqflite`, `shared_preferences`, `Navigator.push` dengan constructor.
- Token API ikut ter-commit.
- Test yang memanggil jaringan sungguhan.

## 3. Identitas proyek (W10)

| Hal | Nilai |
|---|---|
| Nama proyek | `cariikan_2017` |
| Perintah buat | `flutter create --org dev.appmob.abidy cariikan_2017` |
| applicationId | `dev.appmob.abidy.cariikan_2017` |
| Label di HP | `CariIkan 2017` |
| Berkas M3 | `AppMob-UAS-2411532017-AchmadAbidyR.apk`, `...-source.zip`, `.pdf` |

## 4. Sumber data

### Global Fishing Watch API v3
- Base: `https://gateway.api.globalfishingwatch.org/v3`
- Auth: header `Authorization: Bearer <token>`. Token dibaca dari `const String.fromEnvironment('GFW_TOKEN')`, dikirim lewat `--dart-define=GFW_TOKEN=...`. Tidak pernah di-commit.
- Lisensi CC BY-NC 4.0: tampilkan "Powered by Global Fishing Watch" di Login dan Profil.
- Endpoint:
  - `GET /events?datasets[0]=<dataset>&flags[0]=IDN&start-date=YYYY-MM-DD&end-date=YYYY-MM-DD&limit=20&offset=N`
    - dataset per jenis: `public-global-fishing-events:latest`, `public-global-encounters-events:latest`, `public-global-port-visits-events:latest`
    - Filter "Semua" = ketiga dataset sekaligus (`datasets[0]`, `[1]`, `[2]`).
    - Paginasi: `nextOffset` di respons; berhenti jika tidak ada.
  - `GET /vessels/search?query=<min 3 huruf>&datasets[0]=public-global-vessel-identity:latest&limit=20`
- Field yang dipakai dari event: `id`, `type`, `start`, `end`, `position.lat/lon` (bisa string atau angka, parse keduanya), `regions.eez`, `distances.startDistanceFromShoreKm`, `vessel.id/name/flag/ssvid`.
- Field dari vessel search: `selfReportedInfo[0].shipname/flag/ssvid/callsign/imo`, `combinedSourcesInfo[0].geartypes[0].name`, `id` diambil dari `selfReportedInfo[0].id`.
- Error yang ditangani: 401/403 (token), 404, 422, 429 (batas harian), 503, timeout 15 detik, tanpa internet (`SocketException`). Semua jadi pesan bahasa Indonesia.
- Belum terverifikasi tanpa token: filter `flags[0]` pada GET dan ejaan dataset encounter. Verifikasi saat token tersedia; jika `flags` ditolak, filter bendera dilakukan di sisi aplikasi.

### Gambar network (W2)
- Bendera: `https://flagcdn.com/w160/<iso2>.png`, ISO3 dari GFW dipetakan ke ISO2 lewat tabel kecil di kode.
- Peta: satu petak OSM `https://tile.openstreetmap.org/{z}/{x}/{y}.png` dihitung dari lat/lon, penanda di atasnya dengan `Stack`. Atribusi "© OpenStreetMap".
- Keduanya memakai `loadingBuilder` dan `errorBuilder`.

### Lokasi HP (fitur Terdekat)
- Paket `geolocator`. Izin `ACCESS_COARSE_LOCATION` dan `ACCESS_FINE_LOCATION`.
- GFW GET tidak punya filter radius, jadi aplikasi mengambil hingga 100 aktivitas terbaru (5 halaman × 20), menghitung jarak Haversine di HP, menyaring per radius (50/100/200 km), lalu mengurutkan. Batasan ini dicatat di laporan.

## 5. Layar dan navigasi (W1)

```
AuthGate (authStateChanges)
 ├─ belum login → LoginPage ⇄ RegisterPage
 └─ sudah login → HomeShell (NavigationBar, 5 tab)
       ├─ EventsPage (Beranda) ──push──> EventDetailPage(event)
       ├─ NearbyPage (Terdekat) ──push──> EventDetailPage(event)
       ├─ SearchPage (Cari) ──push──> VesselDetailPage(vessel)
       ├─ WatchlistPage (Pantauan) ──push──> VesselDetailPage(dari SavedVessel)
       └─ ProfilePage (Profil & pengaturan, logout)
```
Data dikirim lewat constructor (`EventDetailPage(event: e)`).

## 6. Arsitektur

```
lib/
  main.dart                  Firebase.initializeApp, MultiProvider, tema, AuthGate
  firebase_options.dart      hasil flutterfire configure (milik pengguna)
  models/   fishing_event.dart, vessel.dart, saved_vessel.dart
  services/ gfw_api_service.dart, auth_service.dart, database_service.dart,
            settings_service.dart, location_service.dart
  providers/ events_provider.dart, watchlist_provider.dart, settings_provider.dart,
             search_provider.dart, nearby_provider.dart
  pages/    auth_gate, login, register, home_shell, events, event_detail, nearby,
            search, vessel_detail, watchlist, profile
  widgets/  event_card, flag_image, map_tile, state_views (loading/empty/error)
  utils/    geo.dart (haversine, tile x/y), country_codes.dart, auth_messages.dart
test/
```

Alur data: widget → `context.read<Provider>().aksi()` → service → API/SQLite → provider `notifyListeners()` → widget `context.watch` membangun ulang.

Provider (W3):
- `EventsProvider`: status `loading | data | empty | error`, filter jenis, daftar, `loadMore()` untuk infinite scroll, `refresh()` untuk pull-to-refresh.
- `WatchlistProvider`: daftar `SavedVessel` dari SQLite; dipakai di Beranda/Detail (ikon tersimpan), Detail kapal (tombol simpan), dan Pantauan. Ini syarat "dua halaman atau lebih".
- `SettingsProvider`: mode gelap dan rentang hari; dibaca `MaterialApp` dan `EventsProvider`.
- `SearchProvider`: query dengan debounce 500 ms (bonus).
- `NearbyProvider`: izin lokasi, posisi, radius, hasil terurut.

Service menerima dependensinya lewat constructor (`http.Client`, token) supaya test bisa memberi versi palsu.

## 7. Penyimpanan lokal (W5)

SQLite `cariikan.db`, versi 1, tabel `watchlist`:

| Kolom | Tipe |
|---|---|
| vessel_id | TEXT PRIMARY KEY |
| name | TEXT NOT NULL |
| flag | TEXT |
| ssvid | TEXT |
| gear | TEXT |
| note | TEXT |
| saved_at | INTEGER (millis) |

Operasi: tambah (insert replace), tampil (query order by saved_at desc), ubah catatan (update), hapus (delete).

shared_preferences: `dark_mode` (bool), `range_days` (int: 7/30/90), `last_event_filter` (string).

## 8. Animasi dan gesture (W6)

- Hero: bendera dari kartu ke detail, tag `flag-<event.id>`.
- Animasi lain: `AnimatedSwitcher` saat status data berganti, plus `AnimatedContainer` pada tombol Simpan.
- Gesture: `Dismissible` (geser hapus) di Pantauan, `onLongPress` ubah catatan, `RefreshIndicator` di Beranda.

## 9. Autentikasi (W7)

Firebase Auth email/password. `AuthGate` mendengar `authStateChanges()`. Kode error Firebase (`invalid-email`, `user-not-found`, `wrong-password`, `invalid-credential`, `email-already-in-use`, `weak-password`, `network-request-failed`, `too-many-requests`) dipetakan ke kalimat Indonesia di `utils/auth_messages.dart`.

Proyek Firebase dibuat pemilik dengan `flutterfire configure`; berkas konfigurasi tidak bisa dibuat dari sesi ini.

## 10. Pengujian (W8)

Minimal tiga, semua tanpa jaringan:
1. Unit: `FishingEvent.fromJson` dari contoh JSON (lat/lon string dan angka).
2. Unit: `haversineKm` antara dua titik yang jaraknya diketahui.
3. Unit: `EventsProvider` dengan `FakeGfwApiService` → status `data`, `empty`, `error`.
4. Unit: `authMessage(code)`.
5. Widget: `ErrorView` menampilkan pesan dan memanggil `onRetry` saat "Coba lagi" diketuk.

`flutter analyze` harus nol error.

## 11. Rilis (W9)

- `android/app/build.gradle(.kts)` membaca `key.properties` bila ada; jika tidak, build release jatuh ke debug signing agar tetap bisa dicoba.
- Keystore dibuat pemilik sendiri di laptopnya (`keytool`), tidak di-commit; `.gitignore` memuat `*.jks`, `*.keystore`, `key.properties`.
- Izin `INTERNET` dan lokasi di `android/app/src/main/AndroidManifest.xml`. Ikon peluncur sendiri via `flutter_launcher_icons`.

## 12. Tampilan

Plus Jakarta Sans (font kustom dibundel di `assets/fonts`), logo di `assets/images/logo.png`. Warna: navy `#0B2A3C`, latar `#F3F6F7`, aksen teal `#0B7A70`, oranye `#C25E12`, merah error `#B3261E`. Material 3 dengan `ColorScheme` dari warna tersebut, mode gelap tersedia. Target sentuh ≥ 48 dp, `Semantics`/`tooltip` pada tombol ikon.

## 13. Pendekatan yang dipertimbangkan

1. **Daftar utama = aktivitas (dipilih).** Beranda langsung berisi data tanpa mengetik, cocok untuk skenario demo.
2. Daftar utama = hasil cari kapal. Beranda kosong sampai pengguna mengetik minimal 3 huruf; demo jadi lebih lambat.
3. Pakai `POST /events` dengan geometri untuk fitur Terdekat. Lebih akurat, tetapi menambah bentuk request yang tidak diajarkan dan sulit dijelaskan; ditolak demi Haversine di HP.

## 14. Keputusan yang diambil Claude (bisa dikoreksi)

- Rentang tanggal default 30 hari, berakhir 4 hari lalu (data GFW tertunda sekitar 3 hari).
- Batas 100 aktivitas untuk fitur Terdekat.
- Debounce 500 ms, timeout HTTP 15 detik.
- Hapus dari Pantauan langsung terjadi dengan SnackBar "Batal".

## 15. Di luar kendali sesi ini

- Token GFW, proyek Firebase, keystore, dan pemasangan di HP harus dilakukan pemilik.
- Riwayat commit 15 commit dalam 3 minggu: harus berasal dari pengerjaan pemilik; tanggal commit tidak dipalsukan.
