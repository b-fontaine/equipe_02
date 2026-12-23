// États de l'écran des routes : ce que la page doit afficher à chaque instant.
import 'package:equatable/equatable.dart';

import '../domain/entities/route_brume.dart';

sealed class RoutesState extends Equatable {
  const RoutesState();

  @override
  List<Object?> get props => [];
}

/// Les routes sont en cours de lecture.
final class RoutesChargement extends RoutesState {
  const RoutesChargement();
}

/// L'écran est prêt : la liste des routes et un éventuel message d'alerte.
final class RoutesPret extends RoutesState {
  const RoutesPret({required this.routes, this.alerte});

  final List<RouteBrume> routes;
  final String? alerte;

  @override
  List<Object?> get props => [routes, alerte];
}

/// Une erreur inattendue empêche d'afficher l'écran.
final class RoutesErreur extends RoutesState {
  const RoutesErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
