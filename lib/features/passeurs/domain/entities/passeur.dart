// Un passeur du comptoir : sa voie, son rang, son renom cumulé et son souffle.
import 'package:equatable/equatable.dart';

import 'voie.dart';

class Passeur extends Equatable {
  const Passeur({
    this.id,
    required this.pseudonyme,
    required this.voie,
    required this.rang,
    required this.renom,
    required this.souffleActuel,
    this.proprietaireId,
  });

  /// Absent tant que le passeur n'est pas enregistré.
  final int? id;

  /// Pseudonyme fictif, jamais un nom de personne.
  final String pseudonyme;
  final Voie voie;
  final int rang;
  final int renom;
  final int souffleActuel;

  int get souffleMaximum => voie.souffleMaximum(rang);

  double get tauxDeSouffle => (souffleActuel / souffleMaximum).clamp(0.0, 1.0);

  /// Identifiant de l'utilisateur qui possède cette fiche, s'il y en a un.
  final String? proprietaireId;

  Passeur copyWith({
    int? id,
    String? pseudonyme,
    Voie? voie,
    int? rang,
    int? renom,
    int? souffleActuel,
  }) => Passeur(
    id: id ?? this.id,
    pseudonyme: pseudonyme ?? this.pseudonyme,
    voie: voie ?? this.voie,
    rang: rang ?? this.rang,
    renom: renom ?? this.renom,
    souffleActuel: souffleActuel ?? this.souffleActuel,
    proprietaireId: proprietaireId,
  );

  @override
  List<Object?> get props => [
    id,
    pseudonyme,
    voie,
    rang,
    renom,
    souffleActuel,
    proprietaireId,
  ];
}
