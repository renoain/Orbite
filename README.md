# Orbite

Aplikasi belajar tata surya interaktif 3D. Orbite menggabungkan penjelajahan planet, irisan interior, simulasi musim, gerhana, fase Bulan, informasi rasi bintang, dan kuis yang jawabannya diperiksa server.

Proyek ini adalah prototipe untuk tugas kuliah S1 Sistem Informasi, Universitas Negeri Surabaya.

## Fitur

| Kelompok | Fitur |
|---|---|
| Jelajah | Tata surya 3D (putar, zoom, jeda), daftar dan pencarian planet, detail dan perbandingan planet, paspor planet yang sudah dikunjungi |
| Interior | Lapisan interior planet beserta kedalaman, suhu, dan komposisi; irisan interior per planet di halaman fokus |
| Simulasi | Musim (kemiringan sumbu Bumi 23,44°), gerhana (umbra dan penumbra), fase Bulan |
| Belajar | Kuis per planet dan trivia dengan penilaian di server, delapan rasi bintang, fakta harian |
| Akun | Daftar, masuk, dan keluar (Laravel Sanctum), penanda planet yang sudah dikunjungi |
| Lainnya | Onboarding, tutorial beranda, dukungan sebagian label bahasa Indonesia dan Inggris |

## Teknologi

| Bagian | Yang dipakai |
|---|---|
| Aplikasi | Flutter (Dart `^3.13.5`) |
| Visual 3D | `three_dart`, `flutter_gl`, `three_dart_jsm` |
| HTTP dan penyimpanan | `dio`, `flutter_secure_storage`, `shared_preferences` |
| UI | `google_fonts`, `intl`, `flutter_localizations`, `equatable`, `circle_bottom_navigation`, `showcaseview` |
| Backend | Laravel 13 (`^13.17`), Laravel Sanctum (`^4.5`), PHP `^8.3` |
| Database | SQLite (default pengembangan), MySQL/MariaDB |

## Arsitektur

```text
Aplikasi Flutter  --HTTP/JSON-->  REST API Laravel  --ORM-->  SQLite/MySQL
        |
        +-- aset lokal: gambar, tekstur 3D, dan sebagian konten
```

- Kode Flutter diatur per fitur di `lib/features/`, dengan lapisan `presentation`, `domain`, dan `data`.
- Komponen kanvas 3D yang dipakai bersama ada di `lib/core/widgets/three_scene_canvas.dart`.
- Klien API dan penyimpanan token ada di `lib/core/api/` dan `lib/core/storage/`.
- Backend ada di folder `api/` (monorepo).

Penjelasan lengkap ada di [`docs/architecture.md`](docs/architecture.md).

## Struktur folder

```text
orbite/
├── lib/            Kode Flutter (core/, features/, app.dart)
├── test/           Tes Flutter
├── assets/         Gambar, tekstur, model, dan data lokal
├── api/            Backend Laravel
├── docs/           Dokumentasi (PRD, arsitektur, kontrak API, ADR)
└── tools/          Skrip bantu (unduh aset, buat data kuis)
```

## Prasyarat

- Flutter SDK (Dart `^3.13.5`)
- PHP 8.3 atau lebih baru dan Composer
- SQLite (default) atau MySQL/MariaDB
- Chrome, atau emulator/perangkat Android

## Menjalankan proyek

### 1. Backend (Laravel)

```bash
cd api
composer install
copy .env.example .env
php artisan key:generate
```

`api/.env.example` memakai SQLite. Pastikan `api/database/database.sqlite` ada. Buat file kosong bila belum ada:

```bash
# Windows
type nul > database/database.sqlite

# macOS/Linux
touch database/database.sqlite
```

Untuk MySQL atau MariaDB, ubah `api/.env`:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=orbite_db
DB_USERNAME=root
DB_PASSWORD=
```

Buat database `orbite_db` lebih dulu, lalu jalankan migrasi dan seeder:

```bash
php artisan migrate --seed
```

Jalankan server:

```bash
php artisan serve
```

API aktif di `http://localhost:8000/api/v1`.

### 2. Aplikasi (Flutter)

Dari folder utama proyek:

```bash
flutter pub get
flutter run -d chrome
```

Alamat API dapat diubah lewat `--dart-define`. Contoh untuk emulator Android:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Jika Chrome menampilkan galat CORS, periksa `api/config/cors.php`.

### Data awal

Seeder mengisi tabel `planets`, `interior_layers`, dan `quiz_questions`. `DatabaseSeeder` juga membuat akun contoh `test@example.com` dengan password `password`. Ganti password atau hapus akun itu sebelum aplikasi dipakai di luar komputer sendiri.

## Endpoint API

Base URL: `http://localhost:8000/api/v1`

| Method | Endpoint | Auth | Keterangan |
|---|---|---|---|
| GET | `/planets` | - | Daftar planet |
| GET | `/planets/{id}` | - | Detail planet |
| GET | `/planets/{id}/layers` | - | Lapisan interior |
| GET | `/planets/{id}/quiz` | - | Soal kuis planet tanpa kunci jawaban |
| GET | `/quizzes/trivia` | - | Soal trivia tanpa kunci jawaban |
| POST | `/quizzes/answers` | - | Kirim jawaban, server mengembalikan benar atau salah dan pembahasan |
| GET | `/quizzes/zodiac` | - | Data zodiak per planet, belum dipakai tampilan |
| GET | `/quizzes/daily-fact` | - | Fakta harian per planet, tampilan masih memakai data lokal |
| POST | `/register` | - | Daftar akun |
| POST | `/login` | - | Masuk, mengembalikan token |
| POST | `/logout` | Bearer | Keluar |
| GET | `/me` | Bearer | Data pengguna |
| GET | `/me/passport` | Bearer | Daftar planet yang dikunjungi |
| POST | `/me/passport` | Bearer | Tandai planet sebagai dikunjungi |

Pendaftaran dibatasi 10 permintaan per menit per IP, login 5 permintaan per menit per email dan IP, serta jawaban kuis 60 permintaan per menit per pengguna atau IP. Daftar route ada di `api/routes/api.php`, dan sebagian kontrak ada di [`docs/api-contract.md`](docs/api-contract.md).

## Pengujian

```bash
# Flutter
flutter analyze
flutter test

# Laravel
cd api
php artisan test
```

Tes Flutter mencakup widget dan tata letak layar utama, alur autentikasi, paspor planet, progres trivia, dan render kanvas 3D. Tes Laravel mencakup autentikasi, konten planet, dan kuis.

## Dokumentasi

| Dokumen | Isi |
|---|---|
| [`docs/prd.md`](docs/prd.md) | Kebutuhan produk |
| [`docs/architecture.md`](docs/architecture.md) | Arsitektur |
| [`docs/api-contract.md`](docs/api-contract.md) | Kontrak API |
| [`docs/database-schema.md`](docs/database-schema.md) | Skema database |
| [`docs/security.md`](docs/security.md) | Keamanan |
| [`docs/setup-guide.md`](docs/setup-guide.md) | Panduan setup |
| [`docs/testing-strategy.md`](docs/testing-strategy.md) | Strategi pengujian |
| [`docs/content-source.md`](docs/content-source.md) | Sumber konten |
| [`docs/assets-inventory.md`](docs/assets-inventory.md) | Inventaris aset |
| [`docs/adr/`](docs/adr) | Catatan keputusan arsitektur |

## Keterbatasan saat ini

- Belum diuji oleh pengguna lain.
- Rasi bintang, fakta harian, dan lapisan interior di halaman fokus planet masih dibaca dari `assets/mock/`.
- Endpoint zodiak dan fakta harian sudah ada di API, tetapi tampilan memakai data lokal.
- Model gerhana menyederhanakan orbit Bulan sebagai bidang datar, sehingga inklinasi orbit tidak ditampilkan.
- Lapisan interior 3D dibuat dari bentuk sederhana dan ketebalan lapisannya tidak sesuai skala.
- Performa render belum diukur pada perangkat kelas menengah.
- Pemilih bahasa belum ada di antarmuka. String Indonesia dan Inggris baru mencakup sebagian label di `lib/app_localizations.dart`.
- Dialog edit profil, ganti email, dan ganti password di halaman pengaturan belum menyimpan perubahan ke server.
- Beberapa dokumen di `docs/` masih berupa template dan perlu diperbarui.

## Sumber konten dan lisensi

Konten ilmiah bersumber terutama dari NASA, antara lain [Planetary Fact Sheet](https://nssdc.gsfc.nasa.gov/planetary/factsheet/). Daftar sumber ada di [`docs/content-source.md`](docs/content-source.md) dan daftar aset di [`docs/assets-inventory.md`](docs/assets-inventory.md).

- Sebagian kode rendering 3D dan tekstur diadaptasi dari repositori [Yczar/solar-system](https://github.com/Yczar/solar-system).
- Gambar irisan interior planet berasal dari repositori `SJellen/planets-fact-site`. Repositori tersebut tidak mencantumkan lisensi, jadi verifikasi atau ganti gambar ini sebelum distribusi publik.
- Repositori ini belum memiliki berkas lisensi.

## Penulis

Reno Alfaridzi Ilham Nugroho (24051214221), S1 Sistem Informasi, Fakultas Teknik, Universitas Negeri Surabaya.
