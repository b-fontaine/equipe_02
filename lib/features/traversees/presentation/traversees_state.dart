// États de l'écran de jugement des traversées.
import 'package:equatable/equatable.dart';

import '../domain/entities/passeur.dart';
import '../domain/entities/traversee.dart';
import 'donnees_demo.dart';

sealed class TraverseesState extends Equatable {
  const TraverseesState();

  @override
  List<Object?> get props => [];
}

final class TraverseesChargement extends TraverseesState {
  const TraverseesChargement();
}

final class TraverseesPret extends TraverseesState {
  const TraverseesPret({
    required this.historique,
    this.passeurs = passeursDemo,
    this.derniereTraversee,
  });

  final List<Traversee> historique;
  final List<Passeur> passeurs;
  final Traversee? derniereTraversee;

  @override
  List<Object?> get props => [historique, passeurs, derniereTraversee];
}

final class TraverseesErreur extends TraverseesState {
  const TraverseesErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
