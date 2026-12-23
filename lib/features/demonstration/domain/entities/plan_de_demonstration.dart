// Le plan d'un jeu de démonstration : ce qu'il faut créer, sans aucun aléa à tirer.
import 'package:equatable/equatable.dart';

import '../../../passeurs/domain/entities/voie.dart';
import '../../../routes_brume/domain/entities/route_brume.dart';

/// Un passeur à inscrire au rang 1.
class PasseurDemo extends Equatable {
  const PasseurDemo({
    required this.pseudonyme,
    required this.voie,
    this.proprietaireId,
  });

  final String pseudonyme;
  final Voie voie;
  final String? proprietaireId;

  @override
  List<Object?> get props => [pseudonyme, voie, proprietaireId];
}

/// Une traversée à juger : le passeur et la route sont désignés par leur rang dans le plan.
class TraverseeDemo extends Equatable {
  const TraverseeDemo({
    required this.indexPasseur,
    required this.indexRoute,
    required this.eclat,
    required this.jugeLe,
  });

  final int indexPasseur;
  final int indexRoute;
  final int eclat;

  /// Instant du jugement, en UTC.
  final DateTime jugeLe;

  @override
  List<Object?> get props => [indexPasseur, indexRoute, eclat, jugeLe];
}

class PlanDeDemonstration extends Equatable {
  const PlanDeDemonstration({
    required this.passeurs,
    required this.routes,
    required this.traversees,
  });

  final List<PasseurDemo> passeurs;
  final List<RouteBrume> routes;

  /// Dans l'ordre du temps : chaque traversée est jugée avec l'état du passeur à cet instant.
  final List<TraverseeDemo> traversees;

  @override
  List<Object?> get props => [passeurs, routes, traversees];
}
