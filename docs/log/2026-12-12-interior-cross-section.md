# Log Sesi - Irisan Interior Planet

Tanggal: 2026-12-12
Status: lingkup sesi selesai, siap dilanjutkan.

## Tujuan Sesi

Mengganti tekstur permukaan di `PlanetFocusPage` dengan gambar irisan interior per planet.

## Hasil

- 8 PNG cross-section di `assets/images/interior/`: `mercury`, `venus`, `earth`, `mars`, `jupiter`, `saturn`, `uranus`, `neptune` (`*_internal.png`).
- Sumber: repo `SJellen/planets-fact-site`, folder `public/assets/planet-*-internal.svg`. Dirender ke PNG 900x900 berlatar transparan dengan Chrome headless.
- `PlanetFocusPage` memakai `Image.asset` dan label semantik (`lib/features/planet_focus/presentation/pages/planet_focus_page.dart`).
- `pubspec.yaml` mendaftarkan 8 PNG satu per satu. JPG NASA di folder yang sama sengaja tidak di-bundle agar tidak menambah ~3,5 MB.
- Tes aset baru: `test/interior_assets_test.dart`.

## Verifikasi Terakhir

- `flutter analyze`: hanya 8 temuan lama di `lib/features/trivia/presentation/pages/trivia_page.dart`, tidak ada di file yang diubah.
- `flutter test test/interior_assets_test.dart test/focus_interior_test.dart`: lulus.
- `flutter test` penuh: 14 lulus, 2 gagal di `TriviaPage` (sudah gagal sebelum sesi ini).

## Belum Selesai dan Risiko

- Lisensi aset GitHub belum jelas: repo tidak punya berkas LICENSE, aset berasal dari challenge Frontend Mentor. Catatan ada di `docs/content-source.md` bagian 9. Untuk rilis publik, ganti dengan sumber domain publik (NASA/Wikimedia) atau pastikan izin.
- `trivia_page.dart` punya field/metode tak terpakai dan 2 tes `TriviaPage` gagal. Belum disentuh.
- `assets/images/interior/*_interior.jpg` tidak di-bundle. Fallback `image_fallback` di `api/database/seeders/InteriorLayerSeeder.php` untuk `earth_crust.jpg` dan `mars_interior.jpg` bisa gagal bila `IMAGE_CDN_BASE` kosong.
- `PlanetFocusPage` menampilkan irisan planet yang sama untuk setiap halaman lapisan; teks lapisan berubah saat digeser.

## Langkah Berikutnya

1. Perbaiki `TriviaPage` dan tesnya.
2. Ganti aset interior dengan sumber berlisensi jelas bila akan dirilis publik.
3. Rapikan fallback gambar interior di backend/seeder.
4. Verifikasi visual di app nyata (`flutter run -d chrome`) pada route `/focus`.

## Cara Melanjutkan

- Baca `AGENTS.md`, `.agents/rules/flutter.md`, lalu dokumen ini.
- File kunci: `lib/features/planet_focus/presentation/pages/planet_focus_page.dart`, `pubspec.yaml`, `docs/assets-inventory.md`, `docs/content-source.md`, `docs/changelog.md`.
- Jalankan `flutter analyze` dan `flutter test` sebelum menutup pekerjaan.

## Suggested Skills

- `handoff` untuk sesi lanjutan.
- `flutter-fix-layout-issues` bila menyentuh layout.
- `diagnosing-bugs` untuk 2 tes `TriviaPage` yang gagal.
- `antislop` (mode DURING) untuk perubahan UI berikutnya.
