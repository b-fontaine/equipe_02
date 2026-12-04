// Entité métier représentant un passeur du comptoir.
import 'package:equatable/equatable.dart';

import 'voie.dart';

class Passeur extends Equatable {
  const Passeur({
    required this.nom,
    required this.voie,
    required this.rang,
    required this.renom,
    required this.souffleActuel,
    required this.proprietaire,
  });

  final String nom;
  final Voie voie;
  final int rang;
  final int renom;
  final int souffleActuel;
  final String proprietaire;

  int get souffleMaximum => voie.souffleMaximum(rang);

  bool get estEpuise => souffleActuel == 0;

  Passeur copyWith({int? rang, int? renom, int? souffleActuel}) => Passeur(
    nom: nom,
    voie: voie,
    rang: rang ?? this.rang,
    renom: renom ?? this.renom,
    souffleActuel: souffleActuel ?? this.souffleActuel,
    proprietaire: proprietaire,
  );

  @override
  List<Object?> get props => [
    nom,
    voie,
    rang,
    renom,
    souffleActuel,
    proprietaire,
  ];
}
