# Fitness App - Pelacak Kebugaran (Workout)

Aplikasi mobile berbasis Flutter untuk membantu pengguna berolahraga secara teratur.
Project mata kuliah Pemrograman Berbasis Platform, Universitas Negeri Padang (Kelompok 5).

## Fitur
- **Login dan logout** (simulasi lokal, satu akun per perangkat)
- **Panduan gerak latihan** dengan animasi dan langkah-langkah gerakan
- **8 latihan** dalam 3 kategori (Kekuatan, Core, Kardio) dengan filter kategori
- **Sesi latihan berurutan** (Sesi Cepat dan Sesi Lengkap) dengan **timer jeda istirahat** otomatis
- **Hitung kalori** memakai rumus MET: `kkal = MET x berat badan (kg) x durasi (jam)`
- **Riwayat latihan** tersimpan di database lokal
- **Tracker konsistensi**: streak, grafik 7 hari terakhir, dan target latihan mingguan
- **Pengaturan**: berat badan dan target mingguan

## Teknologi
| Teknologi | Kegunaan |
|---|---|
| Flutter (Dart) | Framework aplikasi |
| provider | State management |
| sqflite | Database SQLite (riwayat latihan) |
| shared_preferences | Penyimpanan pengaturan dan sesi login |

## Struktur Project
```
lib/
├── main.dart
├── database/db_helper.dart
├── models/exercise.dart, workout_log.dart
├── providers/workout_provider.dart, auth_provider.dart
├── screens/
│   ├── login_screen.dart
│   ├── session_screen.dart
│   ├── exercise_detail_screen.dart
│   ├── history_screen.dart
│   ├── consistency_screen.dart
│   └── settings_screen.dart
└── widgets/exercise_animation.dart
```

## Database
Tabel `logs` (SQLite, file `fitness.db`):

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | INTEGER (PK) | Auto increment |
| exercise_name | TEXT | Nama latihan |
| duration_sec | INTEGER | Durasi (detik) |
| kcal | REAL | Kalori terbakar |
| date | TEXT | Waktu latihan (ISO 8601) |

## Cara Menjalankan
```
flutter pub get
flutter run
```
Database sqflite hanya berjalan di perangkat Android (bukan di Chrome).

## Batasan
- Login hanya simulasi lokal, kata sandi belum di-hash
- Belum ada notifikasi dan sinkronisasi online

## Anggota Kelompok 5
- [nama - NIM]
- [nama - NIM]
- [nama - NIM]