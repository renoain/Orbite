# Orbite - Implementation Log

Log implementasi lokal. Riwayat versi resmi ada di `docs/changelog.md`.

## [2026-12-10]

### Ringkasan
- Menghubungkan Cloudinary ke backend Laravel: kredensial server-side, signed upload, dan penyimpanan URL gambar ke database.
- Menyelaraskan seeder dengan public ID aset Cloudinary yang sudah diunggah.

### Perubahan Utama
- `api/.env` (lokal, gitignored): `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`, `CLOUDINARY_FOLDER`, `IMAGE_CDN_BASE`.
- `api/config/orbite.php`: blok `cloudinary`; `image_cdn_base` diturunkan dari cloud name bila kosong.
- `api/app/Services/CloudinaryService.php`: signed upload (SHA-1) dan URL delivery.
- `api/app/Console/Commands/CloudinaryUpload.php`: `php artisan cloudinary:upload <file> --public-id=... --planet=... --layer=...`.
- `PlanetSeeder`/`InteriorLayerSeeder`: public ID `mercury`..`neptune`, `*_interior`, `earth_crust`.
- Docs: ADR 006, pembaruan ADR 004, setup-guide, changelog, architecture.
- Folder Cloudinary `orbite` kosong dibuat oleh upload tes; aset tes sudah dihapus.

### Verifikasi
- `php artisan test`: 2 passed.
- Upload tes ke `orbite/orbite-upload-test` sukses, lalu dihapus.
- Command update DB tes (`Earth / Crust`) sukses; reseed mengembalikan URL.
- 8 planet + 8 layer di DB berisi `https://res.cloudinary.com/seuzoqw7/...`.
- `GET /api/v1/planets`: HTTP 200 dengan `image_url` Cloudinary.

### Catatan
- `log.md` di-ignore `.gitignore`; hanya tersimpan lokal.
- Perubahan Flutter yang belum di-commit tidak ikut di-push pada langkah ini.

## [2026-11-27]

### Ringkasan
- Setup backend Laravel + MySQL di `D:\project\orbite-api` (di luar repo Flutter).
- Dokumentasi setup, roadmap, skema DB, dan API contract diperbarui.
- Menyiapkan network layer Flutter (dio) tanpa mengubah UI.

### Perubahan Utama
- Laravel: migrasi `planets`, `interior_layers`, `trivia`, `user_progress`; seeder 8 planet + 8 lapisan; endpoint `/api/v1/planets`, `/api/v1/planets/{id}`, `/api/v1/planets/{id}/layers`.
- `docs/setup-guide.md`, `docs/roadmap.md` baru; `docs/database-schema.md`, `docs/api-contract.md`, `docs/architecture.md`, `AGENTS.md` diperbarui (lokasi proyek + cara menjalankan).
- Core network: `lib/core/api/api_config.dart`, `api_client.dart`, `lib/core/error/app_failure.dart`.
- Domain `solar_system`: entity `PlanetSummary`, `PlanetDetail`, `InteriorLayer`; `PlanetRepository`; use case `GetPlanets`, `GetPlanet`, `GetInteriorLayers`.
- Data `solar_system`: model `fromJson`/`toJson`, `PlanetRemoteDataSource`, `PlanetRepositoryImpl`.
- DI manual `lib/app/di.dart` (`AppDependencies`).
- Dependency baru: `dio: ^5.7.0`.

### Catatan
- `D:\project\orbite-api` bukan repo git; perubahan Laravel tidak ikut di-push.
- `log.md` di-ignore `.gitignore`, jadi hanya tersimpan lokal.
- UI belum disambungkan ke API; data teknis (distance, diameter, dll.) masih dari mock.

### Verifikasi
- `flutter analyze`: No issues found
- `flutter test`: 13 passed

### Lanjutan (Opsi A: skema planet + API)
- Tabel `planets` ditambah kolom `name_id`, `distance`, `diameter_km`, `day_length_hours`, `orbital_period_days`, `moons`, `gravity`, `texture_url` (migrasi `add_details_to_planets_table`).
- `PlanetSeeder` diubah ke `updateOrCreate` by `order` + data teknis & nama Indonesia; `image_url`/`texture_url` memakai path aset lokal (dev), `image_url` disiapkan untuk URL cloud.
- `PlanetController` mengembalikan semua field baru pada `index` dan `show`.
- Flutter: `PlanetSummary`/`PlanetDetail` + model memuat field baru dan `displayName`.
- Docs: `database-schema.md`, `api-contract.md`, `architecture.md`, ADR `004-skema-planet-dan-strategi-gambar.md`.
- Verifikasi API: `GET /api/v1/planets` mengembalikan field baru.

### Lanjutan 2 (UI → API)
- `PlanetListPage` memakai `AppDependencies.getPlanets` (bukan `assets/mock/planets.json`), filter Matahari, loader injectable.
- `PlanetDetailPage` memakai `getPlanets` + `getPlanet`, field API (`diameterKm`, `dayLengthHours`, `orbitalPeriodDays`, `moons`, `gravity`), gambar asset/network via `NasaImage`.
- Test list tetap offline lewat loader injectable; tambah `test/support/fake_planets.dart`.
- Layar Learn/Compare/Explore/Trivia masih memakai mock.

### Lanjutan 3 (Cloudinary, upload manual)
- Provider gambar: Cloudinary, upload manual sekali; tanpa SDK/kredensial di app.
- Backend: `config/orbite.php` (`IMAGE_CDN_BASE`), `app/Support/ImageUrl.php` (resolve public ID + fallback lokal).
- `PlanetSeeder`/`InteriorLayerSeeder`: `image_id` + fallback, idempoten (`updateOrCreate`); `InteriorLayer` pakai `HasUuids`.
- Public ID: `orbite/planets/<slug>`, `orbite/interior/earth_crust`, `orbite/interior/mars_interior`.
- `texture_url` tetap lokal. Env kosong → aset lokal; env diisi → URL Cloudinary.
- Verifikasi: 8 planet/8 layer, resolve fallback & cloud benar.

### Status & Rilis
- Database `orbite_db` + REST API terverifikasi: migrasi Ran, 8 planet / 8 layer, `GET /api/v1/planets` OK.
- Endpoint: `/api/v1/planets`, `/api/v1/planets/{id}`, `/api/v1/planets/{id}/layers`.
- Commit `bc90b7f` di-push ke `origin/main` (repo Flutter). Backend `D:\project\orbite-api` di luar repo ini (tidak ikut ter-push).
- `log.md` di-ignore `.gitignore` → hanya tersimpan lokal.

## [2026-11-26]

### Ringkasan
- Memperbaiki error kompilasi Home dan Daftar Planet.
- Menambahkan kontrol kecepatan simulasi Tata Surya.
- Daftar Planet memakai model 3D, fallback rotasi 2D dihapus.
- Halaman Learn dirombak sesuai referensi `stitch_preview`.
- Halaman Trivia dirombak dengan alur kuis yang lebih lengkap.

### Perubahan Utama
- `cosmic_explore.dart`: mengembalikan konstanta `_hairline`, `_muted`, `_subtle`, memperbaiki bracket `_DestinationCard`, dan constructor `_OrbitMarkPainter`.
- `solar_system_page.dart` dan `home_scene.dart`: kontrol kecepatan 0.25x sampai 4x, preset 0.5x/1x/2x/4x, dan reset.
- `planet_list_page.dart` dan `rotating_planet_3d.dart`: kartu planet memakai 3D, fallback gambar 2D dihapus, state loading dan error ditambahkan.
- `learn_page.dart`: header, Planet Hari Ini, Menu Cepat, dan Paspor Planet.
- `trivia_page.dart`: header skor, progress, pilihan A-D, feedback, layar hasil, dan restart.
- `home_page.dart` dan `trivia_route.dart`: memakai halaman Learn dan Trivia fitur.
- Test baru: `learn_page_layout_test.dart` dan `trivia_page_test.dart`.

### Verifikasi
- `flutter analyze`: No issues found
- `flutter test`: 11 passed
- Commit `bb3b660` di-push ke `origin/main`
- Backup lokal: `stash@{0}` dengan pesan `backup: learn, trivia, solar system, planet list`

## [2026-11-23]

### Ringkasan
- Overhaul tampilan Home, Daftar Planet, dan Bandingkan Planet.
- Menambahkan Circle Bottom Navigation, memperbaiki kontras TextButton, dan struktur layout hybrid untuk Home.

### Perubahan Utama
- Home menjadi hub dengan Hero, Quick Access, Fakta Harian, dan Paspor Planet.
- Daftar Planet memfilter Matahari, mendukung pencarian, dan menampilkan kartu melingkar.
- Bandingkan Planet memakai selector bertumpuk dan baris metrik.
- TextButton memakai `AppColors.secondary` dengan kontras 9.24:1.
- List lazy memakai `addAutomaticKeepAlives: false` untuk mencegah freeze mouse di desktop.
- File utama: `home_page.dart`, `planet_list_page.dart`, `planet_compare_page.dart`, `app_theme.dart`, `floating_nav_bar.dart`, `nasa_image.dart`, `assets/mock/planets.json`, dan `assets/mock/layers.json`.

### Verifikasi
- `flutter analyze` pada file kunci: No issues found
- `flutter test`: 7 passed, 2 failed karena error pre-existing di `cosmic_explore.dart`
- `flutter build windows --debug`: sukses
