# Kontrak API

## Base URL: `http://localhost:8000/api/v1`

## 1. `GET /planets`

**Deskripsi**: Mengambil daftar semua planet.

**Response (200)**:

```json
{
  "data": [
    {
      "id": "42287733-c713-4609-9e7b-9ebd751ea1ec",
      "name": "Earth",
      "name_id": "Bumi",
      "order": 3,
      "description": "Satu-satunya planet yang diketahui memiliki kehidupan...",
      "fun_fact": "Bumi adalah planet terpadat di tata surya.",
      "image_url": "assets/textures/earth.jpg",
      "texture_url": "assets/textures/earth.jpg",
      "distance": 149.6,
      "diameter_km": 12756,
      "day_length_hours": 24,
      "orbital_period_days": 365,
      "moons": 1,
      "gravity": 1
    }
  ]
}
```

`image_url` dan `texture_url` berisi path aset lokal (contoh `assets/textures/earth.jpg`). Flutter membacanya dengan `Image.asset` dan `TextureLoader` untuk scene 3D.

## 2. `GET /planets/{id}`

**Deskripsi**: Mengambil detail satu planet berdasarkan UUID.

**Response (200)**:

```json
{
  "data": {
    "id": "42287733-c713-4609-9e7b-9ebd751ea1ec",
    "name": "Earth",
    "name_id": "Bumi",
    "order": 3,
    "description": "Satu-satunya planet yang diketahui memiliki kehidupan...",
    "atmosphere": "Satu-satunya planet yang diketahui memiliki kehidupan...",
    "surface_temp": "",
    "fun_fact": "Bumi adalah planet terpadat di tata surya.",
    "image_url": "assets/textures/earth.jpg",
    "texture_url": "assets/textures/earth.jpg",
    "distance": 149.6,
    "diameter_km": 12756,
    "day_length_hours": 24,
    "orbital_period_days": 365,
    "moons": 1,
    "gravity": 1
  }
}
```

## 3. `GET /planets/{id}/layers`

**Deskripsi**: Mengambil lapisan interior planet berdasarkan UUID planet.

**Response (200)**:

```json
{
  "data": [
    {
      "layer_name": "Crust",
      "depth_km": "0-70",
      "temperature_c": "-20 to 50",
      "composition": "Silikat",
      "description": "Kerak Bumi adalah lapisan padat terluar dengan ketebalan 5 sampai 70 km. Kerak samudra lebih tipis dan padat, sedangkan kerak benua lebih tebal dan ringan. Lempeng-lempeng kerak bergerak di atas mantel dan menghasilkan gempa, gunung berapi, serta pegunungan. Kerak inilah tempat semua kehidupan darat dan laut berkembang.",
      "image_url": "assets/images/earth_crust.jpg",
      "fun_fact": "Earth's crust is the outermost solid shell of our planet."
    }
  ]
}
```

## Autentikasi (Laravel Sanctum)

Endpoint auth memakai token Bearer. Kirim header
`Authorization: Bearer <token>` untuk endpoint yang dilindungi.

### 4. `POST /register`

**Deskripsi**: Membuat akun baru dan langsung memberi token.

**Request**:

```json
{
  "name": "Budi",
  "email": "budi@example.com",
  "password": "password123",
  "password_confirmation": "password123",
  "device_name": "orbite-flutter"
}
```

**Response (201)**:

```json
{
  "data": {
    "id": 1,
    "name": "Budi",
    "email": "budi@example.com",
    "created_at": "2026-12-15T10:00:00+07:00"
  },
  "token": "1|sanctum-token-here",
  "token_type": "Bearer"
}
```

**Error**:
- `422` validasi gagal (email duplikat, password kurang dari 8 karakter,
  konfirmasi password tidak sama).
- `429` terlalu banyak percobaan (10 per menit per IP).

### 5. `POST /login`

**Deskripsi**: Autentikasi user dan membuat token baru.

**Request**:

```json
{
  "email": "budi@example.com",
  "password": "password123",
  "device_name": "orbite-flutter"
}
```

**Response (200)**: bentuknya sama dengan `POST /register`.

**Error**:
- `401` email atau password salah.
- `422` validasi gagal.
- `429` terlalu banyak percobaan (5 per menit per email + IP).

### 6. `POST /logout`

**Deskripsi**: Menghapus token yang sedang dipakai. Butuh Bearer token.

**Response (200)**:

```json
{ "message": "Berhasil keluar." }
```

### 7. `GET /me`

**Deskripsi**: Mengambil profil user pemilik token. Butuh Bearer token.

**Response (200)**:

```json
{
  "data": {
    "id": 1,
    "name": "Budi",
    "email": "budi@example.com",
    "created_at": "2026-12-15T10:00:00+07:00"
  }
}
```

**Error**: `401` bila token tidak ada atau sudah tidak valid.

## Catatan
- Semua endpoint menggunakan format UUID untuk ID planet
- CORS perlu dikonfigurasi untuk akses dari Flutter (mobile/web)
- Format tanggal menggunakan ISO 8601