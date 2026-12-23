// États de l'écran des traversées : choix possibles, historique et dernier jugement.
import 'package:equatable/equatable.dart';

import '../../passeurs/domain/entities/passeur.dart';
import '../../routes_brume/domain/entities/route_brume.dart';
import '../domain/entities/traversee.dart';

sealed class TraverseesState extends Equatable {
  const TraverseesState();

  @override
  List<Object?> get props => [];
}

/// Les passeurs, les routes et l'historique sont en cours de lecture.
final class TraverseesChargement extends TraverseesState {
  const TraverseesChargement();
}

/// L'écran est prêt.
final class TraverseesPret extends TraverseesState {
  const TraverseesPret({
    required this.passeurs,
    required this.routes,
    required this.traversees,
    this.dernier,
    this.alerte,
  });

  final List<Passeur> passeurs;
  final List<RouteBrume> routes;

  /// L'historique, les plus récentes d'abord.
  final List<Traversee> traversees;

  /// La traversée qui vient d'être jugée.
  final Traversee? dernier;
  final String? alerte;

  @override
  List<Object?> get props => [passeurs, routes, traversees, dernier, alerte];
}

/// Une erreur inattendue empêche d'afficher l'écran.
final class TraverseesErreur extends TraverseesState {
  const TraverseesErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
