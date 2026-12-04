// Entité métier représentant une route de brume proposée aux passeurs.
import 'package:equatable/equatable.dart';

import 'nature_peril.dart';

class RouteBrume extends Equatable {
  const RouteBrume({
    required this.titre,
    required this.nature,
    required this.peril,
    required this.usure,
    required this.renomPromis,
  });

  final String titre;
  final NaturePeril nature;
  final int peril;
  final int usure;
  final int renomPromis;

  @override
  List<Object?> get props => [titre, nature, peril, usure, renomPromis];
}
