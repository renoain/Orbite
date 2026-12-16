# Orbite

Aplikasi belajar tata surya interaktif 3D. Orbite menggabungkan penjelajahan planet, irisan interior planet, simulasi musim, gerhana, dan fase Bulan, informasi rasi bintang, serta kuis yang jawabannya diperiksa server. Antarmuka tersedia dalam bahasa Indonesia dan Inggris.

Proyek ini adalah prototipe untuk tugas kuliah S1 Sistem Informasi, Universitas Negeri Surabaya.

## Fitur

| Kelompok | Fitur |
|---|---|
| Jelajah | Tata surya 3D (putar, zoom, jeda), daftar dan pencarian planet, detail dan perbandingan planet |
| Interior | Lapisan interior planet beserta kedalaman, suhu, dan komposisi |
| Simulasi | Musim (kemiringan sumbu Bumi 23,44°), gerhana (umbra dan penumbra), fase Bulan |
| Belajar | Kuis per planet dan trivia dengan penilaian di server, delapan rasi bintang |
| Akun | Daftar, masuk, dan keluar (Laravel Sanctum), penanda planet yang sudah dikunjungi |
| Lainnya | Onboarding, tutorial beranda, pengaturan bahasa |

## Teknologi

| Bagian | Yang dipakai |
|---|---|
| Aplikasi | Flutter (Dart `^3.13.5`) |
| Visual 3D | `three_dart`, `flutter_gl`, `three_dart_jsm` |
| HTTP dan penyimpanan token | `dio`, `flutter_secure_storage`, `shared_preferences` |
| Backend | Laravel 13 (PHP `^8.3`), Laravel Sanctum |
| Database | MySQL / MariaDB (SQLite untuk pengembangan cepat) |

## Arsitektur

```text
Aplikasi Flutter  --HTTP/JSON-->  REST API Laravel  --ORM-->  MySQL
        |
        +-- aset lokal: gambar, tekstur 3D, dan sebagian konten
```

- Kode Flutter diatur per fitur di `lib/features/`, dengan lapisan `presentation`, `domain`, dan `data`.
- Komponen kanvas 3D yang dipakai bersama ada di `lib/core/widgets/`.
- Backend ada di folder `api/` (monorepo).

Penjelasan lengkap ada di [`docs/architecture.md`](docs/architecture.md).

## Struktur folder

```text
orbite/
├── lib/            Kode Flutter (core/, features/)
├── test/           Tes Flutter
├── assets/         Gambar, tekstur, font, dan data lokal
├── api/            Backend Laravel (database/ berisi migrasi, seeder, dan orbite_database.sql)
├── docs/           Dokumentasi (PRD, arsitektur, kontrak API, ADR)
└── tools/          Skrip bantu (unduh aset, buat data kuis)
```

## Prasyarat

- Flutter SDK (Dart `^3.13.5`)
- PHP 8.3 atau lebih baru dan Composer
- MySQL atau MariaDB (misalnya lewat Laragon)
- Chrome, atau emulator/perangkat Android

## Menjalankan proyek

### 1. Backend (Laravel)

```bash
cd api
composer install
cp .env.example .env        # Windows: copy .env.example .env
php artisan key:generate
```

Atur database di `api/.env`. Untuk MySQL:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=orbite_db
DB_USERNAME=root
DB_PASSWORD=
```

Buat database dan isi datanya dengan **salah satu** cara berikut.

**Cara A, lewat Laravel (disarankan):**

```bash
# buat database kosong bernama orbite_db terlebih dahulu
php artisan migrate --seed
```

**Cara B, lewat skrip SQL:** impor `api/database/orbite_database.sql` (struktur tabel dan data awal).

```bash
# dari folder api/
mysql -u root -p < database/orbite_database.sql
```

Skrip ini membuat database `orbite_db`, jadi pastikan `DB_DATABASE` di `.env` sama.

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

Seeder mengisi tabel `planets`, `interior_layers`, dan `quiz_questions`. Seeder `DatabaseSeeder` juga membuat akun contoh `test@example.com`. Hapus atau ganti passwordnya sebelum aplikasi dipakai di luar komputer sendiri.

## Endpoint API

Base URL: `http://localhost:8000/api/v1`

| Method | Endpoint | Auth | Keterangan |
|---|---|---|---|
| GET | `/planets` | - | Daftar planet |
| GET | `/planets/{id}` | - | Detail planet |
| GET | `/planets/{id}/layers` | - | Lapisan interior |
| GET | `/planets/{id}/quiz` | - | Soal kuis planet (tanpa kunci jawaban) |
| GET | `/quizzes/trivia` | - | Soal trivia (tanpa kunci jawaban) |
| POST | `/quizzes/answers` | - | Kirim jawaban, server mengembalikan benar atau salah dan pembahasan |
| POST | `/register` | - | Daftar akun |
| POST | `/login` | - | Masuk, mengembalikan token |
| POST | `/logout` | Bearer | Keluar |
| GET | `/me` | Bearer | Data pengguna |
| GET, POST | `/me/passport` | Bearer | Daftar dan penanda planet yang dikunjungi |
| GET | `/quizzes/zodiac`, `/quizzes/daily-fact` | - | Sudah tersedia di API, belum dipakai tampilan |

Endpoint pendaftaran, login, dan jawaban kuis dibatasi laju permintaannya. Kontrak lengkap ada di [`docs/api-contract.md`](docs/api-contract.md).

## Pengujian

```bash
# Flutter
flutter analyze
flutter test

# Laravel
cd api
php artisan test
```

Strategi pengujian dijelaskan di [`docs/testing-strategy.md`](docs/testing-strategy.md).

## Dokumentasi

| Dokumen | Isi |
|---|---|
| [`docs/prd.md`](docs/prd.md) | Kebutuhan produk |
| [`docs/architecture.md`](docs/architecture.md) | Arsitektur |
| [`docs/api-contract.md`](docs/api-contract.md) | Kontrak API |
| [`docs/database-schema.md`](docs/database-schema.md) | Skema database |
| [`docs/security.md`](docs/security.md) | Keamanan |
| [`docs/setup-guide.md`](docs/setup-guide.md) | Panduan setup |
| [`docs/adr/`](docs/adr) | Catatan keputusan arsitektur |

## Keterbatasan saat ini

- Belum diuji oleh pengguna lain.
- Rasi bintang, fakta harian, dan lapisan interior di halaman fokus planet masih dibaca dari berkas di `assets/mock/`.
- Model gerhana menyederhanakan orbit Bulan sebagai bidang datar, sehingga inklinasi orbit tidak ditampilkan.
- Lapisan interior 3D dibuat dari bentuk sederhana dan ketebalan lapisannya tidak sesuai skala.
- Performa render belum diukur pada perangkat kelas menengah.

## Sumber konten dan lisensi

Konten ilmiah bersumber terutama dari NASA, antara lain [Planetary Fact Sheet](https://nssdc.gsfc.nasa.gov/planetary/factsheet/). Daftar sumber ada di [`docs/content-source.md`](docs/content-source.md) dan daftar aset di [`docs/assets-inventory.md`](docs/assets-inventory.md).

- Sebagian kode rendering 3D dan tekstur diadaptasi dari repositori [Yczar/solar-system](https://github.com/Yczar/solar-system).
- Gambar irisan interior planet berasal dari repositori `SJellen/planets-fact-site`. Repositori tersebut tidak mencantumkan lisensi, jadi verifikasi atau ganti gambar ini sebelum distribusi publik.
- Repositori ini belum memiliki berkas lisensi.

## Penulis

Reno Alfaridzi Ilham Nugroho (24051214221), S1 Sistem Informasi, Fakultas Teknik, Universitas Negeri Surabaya.
