import 'package:equatable/equatable.dart';

class Zodiac extends Equatable {
  const Zodiac({
    required this.planetId,
    required this.sign,
    required this.element,
    required this.traits,
  });

  final String planetId;
  final String sign;
  final String element;
  final List<String> traits;

  @override
  List<Object?> get props => [planetId, sign, element, traits];
}
