import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const assets = [
    'assets/images/interior/mercury_internal.png',
    'assets/images/interior/venus_internal.png',
    'assets/images/interior/earth_internal.png',
    'assets/images/interior/mars_internal.png',
    'assets/images/interior/jupiter_internal.png',
    'assets/images/interior/saturn_internal.png',
    'assets/images/interior/uranus_internal.png',
    'assets/images/interior/neptune_internal.png',
  ];

  test('interior planet PNG assets are bundled and non-empty', () async {
    for (final asset in assets) {
      final data = await rootBundle.load(asset);
      expect(data.lengthInBytes, greaterThan(0), reason: asset);
    }
  });
}
