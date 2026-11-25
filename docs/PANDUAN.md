# Panduan CariIkan 2017

Panduan ini untuk pemilik proyek: cara menyiapkan, menjalankan, membuat APK rilis, dan bahan laporan serta ujian lisan.

## 1. Yang harus kamu siapkan sendiri

Bagian ini tidak bisa dibuat dari luar laptopmu.

### a. Flutter
Proyek dibuat dengan Flutter **3.50.2 stable** (Dart 3.14). Cek dengan `flutter --version`. Jika lebih lama, jalankan `flutter upgrade`. Versi ini memindahkan Material ke paket `material_ui`, jadi semua file memakai `import 'package:material_ui/material_ui.dart';` (bukan `package:flutter/material.dart` seperti di modul lama).

### b. Token Global Fishing Watch
1. Daftar di https://globalfishingwatch.org/our-apis/ lalu buat token di https://globalfishingwatch.org/our-apis/tokens.
2. Token **tidak pernah** ditulis di kode. Salin `env.example.json` menjadi `env.json` (sudah diabaikan Git) lalu isi tokenmu. Cek dengan `git check-ignore -v env.json`.
3. Jalankan:
   ```bash
   flutter run --dart-define-from-file=env.json
   ```
   Di VS Code cukup tekan F5: `.vscode/launch.json` sudah memakai `env.json`. Di Android Studio isi **Run → Edit Configurations → Additional run args** dengan `--dart-define-from-file=env.json`.
4. Tanpa token, aplikasi tetap jalan tetapi Beranda menampilkan "Token API belum diatur".

### c. Firebase
1. Buat proyek di https://console.firebase.google.com (paket Spark gratis).
2. Authentication → Sign-in method → aktifkan **Email/Password**.
3. Di folder proyek:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Pilih proyekmu dan platform Android. Perintah ini menimpa `lib/firebase_options.dart` (sekarang masih berkas sementara) dan membuat `android/app/google-services.json`.
4. Buat satu akun uji lewat halaman Daftar dan ingat kata sandinya.

### d. Keystore rilis (W9)
```bash
keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
cp android/key.properties.example android/key.properties
```
Isi password di `android/key.properties`, dengan `storeFile=../upload-keystore.jks`. Kedua berkas itu sudah di `.gitignore`. Simpan cadangannya di tempat aman: APK yang ditandatangani keystore lain tidak bisa memperbarui aplikasi yang sudah terpasang.

### e. Repositori GitHub
Buat repo (boleh privat), undang akun dosen **arifanr**, lalu:
```bash
git remote add origin https://github.com/<username>/cariikan_2017.git
git push -u origin main
```
Syarat tugas: minimal 15 commit dalam minimal 3 minggu berbeda. Teruskan commit kecil setiap kali kamu mengubah, mencoba, atau memperbaiki sesuatu. Jangan memalsukan tanggal commit.

## 2. Build APK rilis

```bash
flutter build apk --release --dart-define-from-file=env.json
```
Hasil: `build/app/outputs/flutter-apk/app-release.apk`. Ganti namanya menjadi `AppMob-UAS-2411532017-AchmadAbidyR.apk`, pasang di HP, lalu buka tanpa `flutter run`.

Untuk source zip, kecualikan `build/`, `.dart_tool/`, dan keystore:
```bash
git archive --format=zip -o AppMob-UAS-2411532017-AchmadAbidyR-source.zip HEAD
```
(`git archive` hanya memasukkan berkas yang di-commit, jadi keystore dan folder build otomatis tidak ikut.)

## 3. Skenario demo (sesi 1, maksimal 4 menit)

1. Buka aplikasi → **Login** dengan akun uji.
2. **Beranda** menampilkan daftar aktivitas dari API.
3. Ketuk satu kartu → **Detail** (bendera terbang dengan Hero).
4. Tulis catatan → **Simpan ke Pantauan**.
5. Tutup aplikasi sepenuhnya, buka lagi → tab **Pantauan**: kapal masih ada (SQLite).
6. Matikan internet → Beranda, tarik ke bawah → muncul **error state** dan tombol **Coba lagi**.
7. Nyalakan internet → **Coba lagi** → data muncul.
8. Tab **Profil** → **Keluar**.

## 4. Pemenuhan fitur W1–W10 (untuk tabel laporan)

| Kode | Bukti di aplikasi | File utama |
|---|---|---|
| W1 | Login, Daftar, Beranda, Detail aktivitas, Detail kapal, Terdekat, Cari, Pantauan, Profil; data lewat constructor `EventDetailPage(event:, heroTag:)` | `lib/pages/*.dart`, `home_shell.dart` |
| W2 | `ListView.builder` di Beranda/Terdekat/Pantauan; `Image.network` bendera & peta dengan `loadingBuilder`/`errorBuilder`; logo aset lokal; font Plus Jakarta Sans | `events_page.dart`, `widgets/flag_image.dart`, `widgets/map_tile.dart`, `pubspec.yaml` |
| W3 | `WatchlistProvider` dipakai di Detail aktivitas, Detail kapal, dan Pantauan; `context.watch` untuk tampilan, `context.read` untuk aksi | `providers/watchlist_provider.dart`, `widgets/save_section.dart`, `pages/watchlist_page.dart` |
| W4 | Model `fromJson`; HTTP di `GfwApiService`; cek `statusCode`; timeout 15 detik; keadaan loading/data/kosong/error + Coba lagi | `services/gfw_api_service.dart`, `models/*.dart`, `widgets/state_views.dart` |
| W5 | `dark_mode` dan `range_days` di shared_preferences; tabel `watchlist` di sqflite (tambah, tampil, ubah, hapus) | `services/settings_service.dart`, `services/database_service.dart` |
| W6 | Hero bendera; `AnimatedSwitcher` antarkeadaan; `AnimatedContainer` tombol Simpan; `Dismissible`, long press, `RefreshIndicator` | `widgets/event_card.dart`, `pages/event_detail_page.dart`, `widgets/save_section.dart`, `pages/watchlist_page.dart` |
| W7 | Firebase Auth email/password; pesan error Indonesia; `AuthGate` memakai `authStateChanges` | `services/auth_service.dart`, `utils/auth_messages.dart`, `pages/auth_gate.dart` |
| W8 | 40 test (unit + widget), semua memakai fake/`MockClient`, tanpa jaringan; `flutter analyze` bersih | `test/` |
| W9 | Signing dari `key.properties`; ikon sendiri; izin INTERNET di manifest utama | `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml` |
| W10 | Proyek `cariikan_2017`, applicationId `dev.appmob.abidy.cariikan_2017`, label `CariIkan 2017` | `pubspec.yaml`, `AndroidManifest.xml`, `build.gradle.kts` |
| Bonus | Pencarian dengan debounce 500 ms; infinite scroll dari API (`nextOffset`) | `providers/search_provider.dart`, `providers/events_provider.dart` |

## 5. Arsitektur dan alur data

```
Widget (pages/, widgets/)
  │  context.read<P>().aksi()          context.watch<P>() → build ulang
  ▼                                            ▲
Provider (providers/)  ── notifyListeners() ───┘
  │
  ▼
Service (services/)
  ├─ GfwApiService ──► Global Fishing Watch API (HTTP GET, JSON)
  ├─ DatabaseService ─► SQLite (sqflite)
  ├─ SettingsService ─► shared_preferences
  ├─ AuthService ─────► Firebase Authentication
  └─ LocationService ─► GPS (geolocator)
```

Contoh alur "tombol Coba lagi ditekan sampai tampilan berubah":
1. `ErrorView` di `events_page.dart` memanggil `context.read<EventsProvider>().load()`.
2. `load()` mengubah `status` ke `loading` lalu `notifyListeners()` → `context.watch` membangun ulang → `LoadingView` muncul (dengan `AnimatedSwitcher`).
3. `load()` memanggil `GfwApiService.fetchEvents(...)` → `http.get` dengan header Bearer dan timeout.
4. `statusCode == 200` → JSON → `FishingEvent.fromJson` per entri.
5. Provider mengisi `items`, status `data` (atau `empty`), lalu `notifyListeners()` → `ListView.builder` tampil.
6. Jika gagal, service melempar `GfwException(pesan)` → status `error` → `ErrorView` dengan pesan itu.

## 6. Dokumentasi layanan luar (untuk laporan)

### Global Fishing Watch API v3
Base URL `https://gateway.api.globalfishingwatch.org/v3`, header `Authorization: Bearer <token>`.

**Daftar aktivitas**
```
GET /events?datasets[0]=public-global-fishing-events:latest
           &datasets[1]=public-global-encounters-events:latest
           &datasets[2]=public-global-port-visits-events:latest
           &flags[0]=IDN&start-date=2026-12-03&end-date=2026-12-10
           &time-filter-mode=START-DATE&limit=20&offset=24174
```
Dua hal penting tentang API ini (diuji ke API asli, Desember 2026):
- **`time-filter-mode=START-DATE`.** Bawaannya `OVERLAP`: semua event yang bersinggungan dengan rentang ikut terkirim, termasuk kapal yang tercatat tertambat di pelabuhan sejak 2016. Dengan `START-DATE`, hanya event yang dimulai di dalam rentang yang dikirim. Nama parameter wajib huruf kecil dengan tanda hubung; `timeFilterMode` dan `maxDuration` ditolak dengan 422.
- **Urutan dari yang terlama.** API tidak punya parameter pengurutan. Karena itu `EventsProvider` meminta 1 item dulu untuk membaca `total` (`countEvents`), lalu mengambil halaman dari belakang (`offset = total − 20`) dan membalik urutannya, sehingga yang terbaru tampil di atas. Gulir ke bawah memuat 20 event yang lebih lama.
Contoh respons (dipersingkat):
```json
{
  "entries": [{
    "id": "a6e00481737d3e2c9903e1f565c51143",
    "type": "fishing",
    "start": "2026-11-20T02:10:00.000Z",
    "end": "2026-11-20T16:10:00.000Z",
    "position": {"lat": "-1.52", "lon": "99.87"},
    "distances": {"startDistanceFromShoreKm": 42.5},
    "vessel": {"id": "…", "name": "…", "flag": "IDN", "ssvid": "525…"}
  }],
  "limit": 20, "offset": 0, "nextOffset": 20, "total": 152
}
```

**Cari kapal**
```
GET /vessels/search?query=sinar&datasets[0]=public-global-vessel-identity:latest&limit=20
```
Field yang dipakai: `entries[].selfReportedInfo[0].{id, shipname, flag, ssvid, callsign, imo}` dan `combinedSourcesInfo[0].geartypes[0].name`.

**Error yang ditangani** (`GfwApiService._messageFor`)

| Kondisi | Pesan di aplikasi |
|---|---|
| Token kosong | Token API belum diatur… |
| 401 | Token API tidak valid. |
| 403 | Akses ke data ini ditolak. |
| 404 | Data tidak ditemukan. |
| 422 | Permintaan tidak valid. |
| 429 | Batas permintaan harian tercapai. |
| 503 | Server Global Fishing Watch sedang sibuk. |
| Timeout 15 detik | Koneksi terlalu lama. |
| Tanpa internet | Tidak ada koneksi internet… |

Batas penggunaan GFW: 50.000 permintaan/hari. Lisensi CC BY-NC 4.0, atribusi "Powered by Global Fishing Watch" ada di Login dan Profil.

### Layanan lain
- **Firebase Authentication** (email/password): `signInWithEmailAndPassword`, `createUserWithEmailAndPassword`, `signOut`, `authStateChanges`.
- **flagcdn.com**: `https://flagcdn.com/w160/id.png` (gambar bendera).
- **OpenStreetMap tiles**: `https://tile.openstreetmap.org/{z}/{x}/{y}.png` dengan User-Agent aplikasi.

## 7. Penyimpanan lokal

SQLite `cariikan.db`, versi 1, tabel `watchlist`:

| Kolom | Tipe | Keterangan |
|---|---|---|
| vessel_id | TEXT PRIMARY KEY | id kapal dari GFW |
| name | TEXT NOT NULL | nama kapal |
| flag | TEXT | kode negara 3 huruf |
| ssvid | TEXT | MMSI |
| gear | TEXT | alat tangkap |
| note | TEXT | catatan pribadi |
| saved_at | INTEGER | waktu simpan (milidetik) |

shared_preferences: `dark_mode` (bool), `range_days` (int: 7, 30, 90).

## 8. Fitur Terdekat: cara kerja dan batasannya

GFW tidak menyediakan filter "dalam radius X km" untuk GET. `NearbyProvider` mengambil hingga 1.000 aktivitas terbaru (5 halaman × 200, dari belakang seperti Beranda), menghitung jarak tiap aktivitas ke lokasi HP dengan rumus Haversine (`utils/geo.dart`), lalu menyaring dan mengurutkan di HP. 1.000 aktivitas terbaru se-Indonesia hanya mencakup sekitar 10 jam terakhir data, jadi daerah yang sepi kapal bisa kosong. Uji dengan API asli: Jakarta 89 aktivitas dalam 100 km, Padang 6. Tulis ini di bagian Kendala laporan.

## 9. Penjelasan singkat per file

| File | Isi |
|---|---|
| `main.dart` | Inisialisasi Firebase, baca pengaturan, daftarkan semua provider dengan `MultiProvider`. |
| `app.dart` | `MaterialApp`, tema terang/gelap dari `SettingsProvider`. |
| `theme.dart` | Warna merek dan `ThemeData`. |
| `pages/auth_gate.dart` | `StreamBuilder` atas `authStateChanges`: belum login → Login, sudah → HomeShell. |
| `pages/home_shell.dart` | `NavigationBar` 5 tab + `IndexedStack`; memuat Beranda saat pertama dibuka dan Terdekat saat tabnya dipilih. |
| `pages/events_page.dart` | Beranda: filter `ChoiceChip`, `RefreshIndicator`, `ListView.builder`, infinite scroll via `ScrollController`. |
| `pages/event_detail_page.dart` | Peta, Hero bendera, fakta, `SaveSection`. |
| `pages/nearby_page.dart` | Radius `SegmentedButton`, keadaan izin lokasi, daftar dengan jarak. |
| `pages/search_page.dart` | `TextField.onChanged` → `SearchProvider.onQueryChanged` (debounce). |
| `pages/watchlist_page.dart` | `Dismissible` + SnackBar Batal, long press → dialog catatan. |
| `pages/profile_page.dart` | Mode gelap, rentang data, atribusi, Keluar. |
| `providers/*.dart` | State + logika; semuanya `ChangeNotifier`. |
| `services/*.dart` | Akses ke luar: HTTP, SQLite, prefs, Firebase, GPS. |
| `models/*.dart` | Kelas data dan `fromJson`/`toMap`. |
| `utils/geo.dart` | Haversine dan perhitungan petak peta OSM. |
| `widgets/state_views.dart` | `LoadingView`, `EmptyView`, `ErrorView`. |

## 10. Latihan live change (sesi 3)

Coba sendiri sebelum ujian, masing-masing di bawah 4 menit:
- Tampilkan field baru di Detail: misalnya `end` sebagai "Selesai" di `FactGrid` (`event_detail_page.dart`).
- Tambah validasi: email harus berakhiran tertentu, atau kata sandi minimal 8 karakter (`register_page.dart`).
- Ubah animasi: durasi `AnimatedSwitcher` jadi 600 ms, atau ganti dengan `FadeTransition`.
- Tambah filter "Berhenti lama" (loitering) di `EventFilter` (`events_provider.dart`).
- Ubah radius Terdekat menjadi 25/50/100 (`NearbyProvider.radiusOptions`).

## 11. Penggunaan AI (untuk laporan bagian 9)

Proyek ini dibuat dengan bantuan Claude (Anthropic): desain layar, struktur kode, implementasi, dan test. Catat ini dengan jujur di laporan, sebutkan bagian mana saja, dan pastikan kamu bisa menjelaskan setiap file di atas tanpa bantuan. Aturan tugas: bagian yang tidak bisa dijelaskan saat ujian dinilai tidak dikuasai.
