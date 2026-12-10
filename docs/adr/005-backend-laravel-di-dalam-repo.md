# ADR 005: Backend Laravel di Dalam Repo Flutter

## Konteks

- Flutter dan Laravel sebelumnya berada di dua folder terpisah: `D:\project\orbite` dan `D:\project\orbite-api`.
- Folder `D:\project\orbite-api` bukan repo git, sehingga perubahan backend tidak ikut ter-commit atau ter-push bersama frontend.
- Perubahan kontrak API (endpoint, model, migrasi) sering berdampingan dengan perubahan Flutter, tetapi riwayatnya terpisah.

## Keputusan

1. Backend Laravel dipindah ke `D:\project\orbite\api` di dalam repo Flutter.
2. Flutter tetap di root repo (`lib/`, `test/`, `assets/`).
3. Folder lama `D:\project\orbite-api` disimpan sebagai arsip/backup dan tidak dipakai lagi.
4. Laravel memakai konfigurasi dan dependensi yang sudah ada (`api/.env`, `api/vendor`, MySQL `orbite_db`); tidak ada perubahan skema atau endpoint.
5. `.gitignore` Laravel yang sudah ada (`api/.gitignore`) tetap berlaku untuk `vendor/`, `.env`, dan artefak build.

## Konsekuensi

- **Positif**:
  - Satu repo untuk frontend dan backend; perubahan API dan UI bisa di-commit bersama.
  - Riwayat backend mulai tercatat di git sejak konsolidasi.
  - Path dokumentasi dan perintah menjalankan menjadi seragam.
- **Negatif**:
  - Ukuran kerja repo bertambah (vendor Laravel ~47 MB, tetapi di-ignore git).
  - Repo lama `D:\project\orbite-api` perlu dihapus manual setelah backup tidak diperlukan agar tidak membingungkan.
- **Tindak lanjut**:
  - Jalankan `flutter analyze` / `flutter test` dari root dan `php artisan test` dari `api/` setelah perubahan struktur.
  - Sinkronkan dokumentasi lain bila path backend berubah lagi.
