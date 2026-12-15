import 'package:orbite/features/progress/domain/entities/zodiac.dart';

class ZodiacModel extends Zodiac {
  const ZodiacModel({
    required super.planetId,
    required super.sign,
    required super.element,
    required super.traits,
  });

  factory ZodiacModel.fromJson(Map<String, dynamic> json) => ZodiacModel(
        planetId: json['planet_id'] as String? ?? '',
        sign: json['sign'] as String? ?? '',
        element: json['element'] as String? ?? '',
        traits: (json['traits'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList(growable: false) ??
            [],
      );
}