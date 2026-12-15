import 'package:orbite/features/progress/domain/entities/daily_fact.dart';

class DailyFactModel extends DailyFact {
  const DailyFactModel({
    required super.planetId,
    required super.fact,
  });

  factory DailyFactModel.fromJson(Map<String, dynamic> json) => DailyFactModel(
        planetId: json['planet_id'] as String? ?? '',
        fact: json['fact'] as String? ?? '',
      );
}