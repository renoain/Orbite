import 'dart:async';

import 'package:three_dart/three_dart.dart' as three;

/// Memuat tekstur dengan batas waktu.
///
/// `three_dart` di web tidak memicu `onError` bila gambar gagal dimuat,
/// sehingga `loadAsync` bisa menggantung selamanya dan memblokir seluruh
/// scene. Helper ini mengembalikan `null` saat gagal/timeout agar pemanggil
/// bisa memakai material warna sebagai fallback.
Future<three.Texture?> loadTextureOrNull(
  String url, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  try {
    return await Future.any<three.Texture?>([
      three.TextureLoader(null).loadAsync(url),
      Future<three.Texture?>.delayed(timeout, () => null),
    ]);
  } catch (_) {
    return null;
  }
}
