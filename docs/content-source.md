# Sumber Konten

## 1. NASA Solar System Exploration

- URL: https://solarsystem.nasa.gov/
- Digunakan untuk: Deskripsi planet, fakta unik, data atmosfer.

## 2. NASA Planetary Fact Sheet

- URL: https://nssdc.gsfc.nasa.gov/planetary/factsheet/
- Digunakan untuk: Data teknis (massa, radius, suhu).

## 3. NASA Lithograph Set

- URL: https://science.nasa.gov/resource/our-solar-system-lithograph-set/
- Digunakan untuk: Ringkasan fakta per objek.

## 4. Repo `Yczar/solar-system`

- URL: https://github.com/Yczar/solar-system
- Digunakan untuk: Kode rendering 3D (`three_dart`), tekstur planet.

## 5. NASA Space Place

- URL: https://spaceplace.nasa.gov/
- Digunakan untuk: Penjelasan musim, gerhana, dan fase Bulan dalam bahasa sederhana.
- Catatan: Halaman musim memakai penjelasan kemiringan sumbu Bumi; halaman gerhana menjelaskan umbra/penumbra.

## 6. NASA Eclipses

- URL: https://science.nasa.gov/eclipses/
- Digunakan untuk: Status dan penjelasan gerhana Matahari/Bulan.

## 7. Data Interior Planet

- Sumber: NASA Solar System Exploration dan NASA Planetary Fact Sheet (lihat bagian 1 dan 2).
- Digunakan untuk: Nama lapisan, kedalaman, suhu, dan komposisi.
- Catatan: Ketebalan lapisan pada scene 3D disederhanakan untuk visualisasi; bukan skala presisi.
- Catatan: Model gerhana mengasumsikan orbit Bulan sejajar bidang ekliptika (model ideal) dan diberi keterangan di layar.

## 8. Catatan Lisensi

- Konten NASA: domain publik (dengan atribusi).
- Kode repo: [cek lisensi repo, misal MIT].

## 9. Gambar Irisan Interior Planet

- Sumber: repo `SJellen/planets-fact-site`, folder `public/assets/planet-*-internal.svg`.
- URL: https://github.com/SJellen/planets-fact-site
- Digunakan untuk: visual irisan interior di `PlanetFocusPage`.
- Format: SVG 450x450 dirender ke PNG 900x900 berlatar transparan dengan Chrome headless.
- Catatan lisensi: repo tidak menyertakan berkas lisensi. Aset berasal dari challenge Frontend Mentor. Verifikasi izin sebelum distribusi publik; untuk rilis, ganti dengan sumber domain publik (NASA/Wikimedia) bila perlu.
- Catatan: file `*_interior.jpg` dari NASA (`PIA25063`, `PIA25062`, `PIA22573`, `PIA16078`) tetap diarsipkan di folder, tetapi tidak didaftarkan di `pubspec.yaml`. Beberapa di antaranya dipakai ulang lintas planet.
