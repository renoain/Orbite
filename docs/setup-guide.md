# Panduan Setup Proyek

## 1. Prasyarat

### Flutter
- Flutter SDK: `^3.13.5`
- IDE: VS Code atau Android Studio
- Perangkat fisik atau emulator

### Laravel
- PHP: `^8.1`
- Composer
- MySQL/MariaDB (Laragon recommended)
- Node.js (untuk Vite)

### Sistem Operasi
- Windows 10/11 (dengan Laragon)
- atau macOS/Linux

## 2. Struktur Proyek

- **Repo (monorepo):** `D:\project\orbite`
- **Flutter (Frontend):** `D:\project\orbite` (root repo)
- **Laravel (Backend):** `D:\project\orbite\api`
- **Arsip lama:** `D:\project\orbite-api` (backup, jangan dipakai)

## 3. Cara Menjalankan

### 1. Jalankan Laravel:
```bash
cd D:\project\orbite\api
php artisan serve
```
API akan berjalan di `http://localhost:8000/api/v1`.

### 2. Jalankan Flutter:
```bash
cd D:\project\orbite
flutter run -d chrome
```

### 3. Pastikan keduanya terhubung:
Flutter memanggil API Laravel di `http://localhost:8000/api/v1`.

### Catatan CORS
Jika ada error CORS, periksa `api/config/cors.php`.

## 4. Database Information

- **Database Name**: `orbite_db`
- **Tables**: `planets`, `interior_layers`, `trivia`, `users`, `user_progress`
- **Default Credentials**: `root`/`password` (kosong untuk Laragon)

## 5. Endpoint API Utama

| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| GET | `/api/v1/planets` | Daftar semua planet |
| GET | `/api/v1/planets/{id}` | Detail planet |
| GET | `/api/v1/planets/{id}/layers` | Lapisan interior planet |

## 6. Troubleshooting

### Masalah Umum

1. **Flutter analyze errors**
   - Jalankan `flutter pub get`
   - Periksa `pubspec.yaml` untuk dependensi yang salah

2. **Laravel migrate errors**
   - Pastikan MySQL sedang berjalan
   - Periksa konfigurasi `.env`
   - Jalankan `php artisan config:clear`

3. **CORS issues**
   - Tambahkan header CORS di Laravel atau gunakan package `fruitcake/laravel-cors`

### Logs

- Laravel: `storage/logs/laravel.log`
- Flutter: `flutter doctor` untuk info sistem

## 7. Cloud Storage (Cloudinary)

Gambar 2D (`image_url`) disajikan dari Cloudinary; tekstur 3D (`texture_url`) tetap lokal. Kredensial Cloudinary hanya disimpan di `api/.env` (server-side), tidak di repo dan tidak di aplikasi Flutter.

### Konfigurasi
Isi `api/.env`:

```env
CLOUDINARY_CLOUD_NAME=<cloud_name>
CLOUDINARY_API_KEY=<api_key>
CLOUDINARY_API_SECRET=<api_secret>
CLOUDINARY_FOLDER=orbite
IMAGE_CDN_BASE=https://res.cloudinary.com/<cloud_name>/image/upload/f_auto,q_auto
```

`IMAGE_CDN_BASE` boleh kosong; nilainya diturunkan otomatis dari `CLOUDINARY_CLOUD_NAME`.

### Upload dan simpan URL ke database

```bash
php artisan cloudinary:upload path/ke/gambar.jpg --public-id=earth --planet=Earth
php artisan cloudinary:upload path/ke/layer.jpg --public-id=earth_crust --planet=Earth --layer=Crust
```

- `--planet` menerima UUID, urutan (`3`), atau nama (`Earth`).
- Tanpa `--planet`, file hanya diupload dan URL ditampilkan.
- `--folder` default `orbite`; `--public-id` default nama file.
- URL dari `secure_url` disimpan ke `planets.image_url` atau `interior_layers.image_url`.

### Seed data gambar yang sudah ada

Public ID mengikuti aset yang sudah diupload: `mercury`, `venus`, `earth`, `mars`, `jupiter`, `saturn`, `uranus`, `neptune`, serta `mercury_interior`, `venus_interior`, `earth_crust`, `mars_interior`, `jupiter_interior`, `saturn_interior`, `uranus_interior`, `neptune_interior`.

```bash
php artisan config:clear
php artisan db:seed --class=PlanetSeeder
php artisan db:seed --class=InteriorLayerSeeder
```

### Verifikasi

`GET /api/v1/planets` → `image_url` berupa `https://res.cloudinary.com/<cloud_name>/...`.

### Catatan
- API secret tidak boleh masuk Flutter atau repo; hanya `api/.env` yang gitignored.
- `f_auto,q_auto` membuat Cloudinary otomatis memilih format/kompresi terbaik.
- Untuk kembali ke aset lokal (dev), kosongkan `IMAGE_CDN_BASE` dan `CLOUDINARY_CLOUD_NAME` lalu reseed.