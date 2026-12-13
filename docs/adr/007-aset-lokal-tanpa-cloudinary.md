# ADR 007: Kembali ke Aset Lokal Tanpa Cloudinary

## Status

Diterima (2026-12-12). Menggantikan ADR 006.

## Konteks

- ADR 004 dan ADR 006 memilih Cloudinary untuk gambar planet dan interior.
- Selama pengembangan, ketergantungan pada jaringan dan layanan eksternal memperlambat debugging dan membuat aplikasi tidak bisa berjalan offline.
- Semua aset sumber sudah tersedia di folder `assets/`, sehingga tidak ada kebutuhan mendesak untuk CDN.

## Keputusan

1. Semua gambar planet, interior, permukaan, dan tekstur 3D disajikan dari aset lokal di `assets/`.
2. Seeder Laravel menyimpan path lokal pada `planets.image_url`, `planets.texture_url`, dan `interior_layers.image_url` (contoh `assets/textures/earth.jpg`).
3. Flutter memakai `Image.asset` untuk gambar 2D dan `TextureLoader` dengan path aset untuk scene 3D.
4. Integrasi Cloudinary dihapus dari backend: `CloudinaryService`, command `cloudinary:upload`, konfigurasi `orbite`, helper `ImageUrl`, variabel `CLOUDINARY_*`, dan `IMAGE_CDN_BASE`.
5. Folder `assets/images/interior/` dan `assets/images/surface/` didaftarkan sebagai direktori di `pubspec.yaml` agar seluruh isinya ikut dibundel.

## Konsekuensi

- Aplikasi dapat berjalan tanpa internet dan tidak bergantung pada kredensial eksternal.
- Ukuran aplikasi bertambah karena gambar dibundel, tetapi ini dapat diterima untuk tahap pengembangan.
- Jika nanti CDN dibutuhkan, strategi dapat ditinjau lewat ADR baru tanpa mengubah struktur tabel.
- Tidak ada lagi rahasia Cloudinary di `api/.env`.

## Verifikasi

- `flutter analyze` dan `flutter test` lulus.
- `php artisan db:seed --class=PlanetSeeder` dan `InteriorLayerSeeder` menyimpan path lokal.
- `GET /api/v1/planets` mengembalikan `image_url` dan `texture_url` berawalan `assets/`.
