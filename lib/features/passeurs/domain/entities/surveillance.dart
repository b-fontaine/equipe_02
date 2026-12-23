// Ce que le greffier doit surveiller : les passeurs épuisés et ceux qui vont changer de rang.
import 'package:equatable/equatable.dart';

import 'passeur.dart';

/// Un passeur à [renomRestant] points de renom du prochain rang.
class PasseurProche extends Equatable {
  const PasseurProche({required this.passeur, required this.renomRestant});

  final Passeur passeur;
  final int renomRestant;

  @override
  List<Object?> get props => [passeur, renomRestant];
}

class Surveillance extends Equatable {
  const Surveillance({required this.epuises, required this.proches});

  /// Les passeurs à 0 souffle, par pseudonyme.
  final List<Passeur> epuises;

  /// Les passeurs proches d'un nouveau rang, par pseudonyme.
  final List<PasseurProche> proches;

  bool get estVide => epuises.isEmpty && proches.isEmpty;

  @override
  List<Object?> get props => [epuises, proches];
}
