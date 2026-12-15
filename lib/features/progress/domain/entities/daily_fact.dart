import 'package:equatable/equatable.dart';

class DailyFact extends Equatable {
  const DailyFact({
    required this.planetId,
    required this.fact,
  });

  final String planetId;
  final String fact;

  @override
  List<Object?> get props => [planetId, fact];
}
