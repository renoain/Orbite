# Inventaris Aset

| Aset | Sumber | Lisensi | Lokasi |
|---|---|---|---|
| Tekstur planet | Repo `Yczar/solar-system` | [cek lisensi] | `assets/textures/` |
| Gambar planet (JPEG) | NASA | Domain publik | `assets/textures/`, `assets/images/surface/` |
| Model 3D (jika ada) | Meshy AI / Pixabay | CC0 | `assets/models/` |
| Font Poppins | Google Fonts | OFL | `assets/fonts/` |
| Tekstur scene Musim, Gerhana, Interior 3D | NASA / repo `Yczar/solar-system` | [cek lisensi] | `assets/textures/` |
| Irisan interior planet (PNG) | Repo `SJellen/planets-fact-site` (aset challenge Frontend Mentor) | Tidak ada berkas lisensi di repo; verifikasi sebelum distribusi publik | `assets/images/interior/*_internal.png` |
| Ilustrasi interior NASA (JPEG) | NASA (`PIA25063`, `PIA25062`, `PIA22573`, `PIA16078`) | Domain publik | `assets/images/interior/` |

Catatan: Scene Musim, Gerhana, dan Interior 3D tidak menambahkan aset biner baru. Ketiganya memakai tekstur planet, Matahari, dan Bulan yang sudah ada (`earth.jpg`, `mars.jpg`, `moon.jpg`, `sun.jpg`, dan seterusnya).
Catatan: Folder `assets/images/interior/` dan `assets/images/surface/` didaftarkan sebagai direktori di `pubspec.yaml`, sehingga seluruh isinya ikut dibundel. Beberapa file dipakai ulang lintas planet (mis. Saturnus, Uranus, dan Neptunus memakai gambar Jupiter), jadi bukan irisan per planet.
Catatan: `*_internal.png` dirender dari SVG 450x450 ke PNG 900x900 berlatar transparan dengan Chrome headless, lalu dipakai di `PlanetFocusPage`.
