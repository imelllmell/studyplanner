# StudyPlanner

Aplikasi pengelolaan jadwal kuliah, catatan, dan tugas mahasiswa berbasis Android menggunakan Flutter.
Proyek Akhir Pemrograman Mobile (Soal A), Kelompok 11.

## Anggota dan Pembagian Tugas

| Nama | NIM | Kontribusi |
|---|---|---|
| Imelda | 241011127 | Fondasi aplikasi (navigasi dan Provider), autentikasi, Cloud Firestore, penyimpanan token dan pengujian Firebase Cloud Messaging, dashboard, REST API dan penyimpanan offline Data Cloud, pengujian, konfigurasi rilis |
| Riagni Saputri | 241011097 | Jadwal, catatan, profil, tema, drawer, SQLite, halaman Tugas dari Dosen, pengujian, README |
| Nabila | 241011076 | Manajemen tugas, notifikasi pengingat tugas, integrasi Firebase Cloud Messaging, ikon dan splash screen |

## Fitur

- Registrasi dan login email dengan sesi tetap aktif (AuthGate)
- Dashboard: jadwal hari ini, tenggat terdekat, catatan penting, progres tugas
- Kelola jadwal kuliah, catatan, dan tugas
- Pencarian catatan, filter per mata kuliah, penanda penting
- Tandai tugas selesai
- Pengingat lokal tugas 1 hari dan 20 menit sebelum tenggat
- Notifikasi push (Firebase Cloud Messaging)
- Data Cloud: daftar post dari REST API, cache offline, dan draf
- Riwayat aktivitas, halaman referensi belajar, mode gelap

## Teknologi

Flutter (Dart ^3.13.3), Provider, Firebase (Authentication, Cloud Firestore, Cloud Messaging), http, sqflite, shared_preferences, flutter_local_notifications.

## Cara Menjalankan

Kebutuhan: Flutter stable dan perangkat atau emulator Android.

```bash
git clone https://github.com/imelllmell/studyplanner.git
cd studyplanner
flutter pub get
flutter run
```

Jika memakai project Firebase sendiri, jalankan `flutterfire configure`, aktifkan login Email/Password, lalu publikasikan `firestore.rules`.

## Cara Menjalankan Test

```bash
flutter analyze
flutter test
flutter test integration_test/app_test.dart   # perlu perangkat/emulator
```

## Build Release

Siapkan `android/key.properties` dan keystore sendiri. Keduanya tidak boleh masuk repository.

```bash
flutter build apk --release
flutter build appbundle --release
```

Skrip `tool/release.ps1` menjalankan analyze, test, lalu build AAB.

## Endpoint API

Basis: `https://jsonplaceholder.typicode.com`

| Metode | Endpoint | Kegunaan |
| --- | --- | --- |
| GET | `/posts` | Mengambil daftar post |
| POST | `/posts` | Mengirim post (simulasi, tidak tersimpan di server) |
| GET | `/todos` | Mengambil tugas dari dosen |
| POST | `/todos` | Membuat tugas (simulasi) |

## Struktur Data Firestore

```
users/{uid}              profil pengguna dan fcmToken
  catatan/{id}           id, judul, isi, mata_kuliah, penting (0/1)
  jadwal/{id}            id, mata_kuliah, hari, jam, ruang
  tugas/{id}             id, judul, tenggat (ISO 8601), selesai (0/1)
```

Security Rules hanya mengizinkan pengguna mengakses data dengan `uid` miliknya.

## Penyimpanan Lokal

SQLite (`studyplanner.db`):

| Tabel | Kolom |
| --- | --- |
| `posts_cache` | id, user_id, title, body |
| `drafts` | id, title, body, created_at, synced |
| `jadwal` | uid, id, mata_kuliah, hari, jam, ruang |
| `tugas` | uid, id, judul, tenggat, selesai |

shared_preferences: `tema_gelap`, `last_email`, `matkul_terakhir`.

## Struktur Folder

```
lib/
  models/         model data
  state/          ChangeNotifier (Provider)
  services/       API, Auth, Firestore, repository
  storage/        SQLite dan shared_preferences
  pages/          halaman aplikasi
  messaging/      pesan FCM
  notifications/  pengingat lokal dan FCM
test/             helpers, unit, widget
integration_test/
tool/             skrip rilis
```
