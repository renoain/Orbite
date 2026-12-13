# ADR 006: Upload Cloudinary dari Backend

## Status

Digantikan oleh ADR 007 (2026-12-12). Integrasi Cloudinary dihapus dan semua aset kembali lokal.

## Konteks

- ADR 004 memilih Cloudinary dengan upload manual dan tanpa kredensial di repo.
- Aset planet dan interior sudah diupload ke Cloudinary, tetapi sebelum ini `image_id` di seeder tidak cocok dengan public ID yang ada sehingga `image_url` tidak menunjuk ke gambar nyata.
- Kebutuhan berikutnya adalah mengunggah gambar dari sisi server lalu menyimpan URL hasil upload ke database tanpa menaruh API secret di Flutter.

## Keputusan

1. Kredensial Cloudinary disimpan hanya di `api/.env`: `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`, dan `CLOUDINARY_FOLDER`.
2. `App\Services\CloudinaryService` menangani signed upload (SHA-1) ke Cloudinary dan membangun URL delivery.
3. `php artisan cloudinary:upload` mengunggah file lokal atau URL, lalu dapat memperbarui `planets.image_url` atau `interior_layers.image_url` lewat opsi `--planet` dan `--layer`.
4. `image_url` tetap menyimpan **URL penuh** (`secure_url`), sesuai ADR 004. `ImageUrl::resolve` dan `IMAGE_CDN_BASE` tetap dipakai untuk membangun URL dari public ID.
5. `IMAGE_CDN_BASE` diturunkan otomatis dari `CLOUDINARY_CLOUD_NAME` bila env tersebut kosong.
6. Public ID mengikuti aset yang sudah ada di akun Cloudinary (`earth`, `earth_crust`, `mars_interior`, dan seterusnya), bukan folder `orbite/planets/...`.

## Konsekuensi

- **Positif**:
  - Gambar dapat diunggah dan URL-nya langsung tersimpan di database.
  - API secret tidak pernah masuk repo atau aplikasi Flutter.
  - Seeder menghasilkan URL Cloudinary yang benar dengan aset yang sudah ada.
- **Negatif**:
  - `api/.env` wajib diisi kredensial; tanpa itu API tetap memakai fallback aset lokal.
  - Public ID root tidak memakai folder proyek; upload baru dari command memakai `CLOUDINARY_FOLDER=orbite` sehingga public ID baru akan berada di folder tersebut.
- **Tindak lanjut**:
  - Ganti public ID lama ke folder `orbite/` bila aset diunggah ulang.
  - Tambahkan validasi tipe/ukuran file bila upload dipindah ke endpoint API.
  - Jangan menambahkan endpoint upload tanpa autentikasi.
