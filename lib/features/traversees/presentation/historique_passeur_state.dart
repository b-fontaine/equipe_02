// États de l'historique d'un passeur, affiché sur sa fiche.
import 'package:equatable/equatable.dart';

import '../domain/entities/traversee.dart';

sealed class HistoriquePasseurState extends Equatable {
  const HistoriquePasseurState();

  @override
  List<Object?> get props => [];
}

/// L'historique est en cours de lecture.
final class HistoriqueChargement extends HistoriquePasseurState {
  const HistoriqueChargement();
}

/// Les traversées du passeur, les plus récentes d'abord.
final class HistoriquePret extends HistoriquePasseurState {
  const HistoriquePret(this.traversees);

  final List<Traversee> traversees;

  @override
  List<Object?> get props => [traversees];
}

/// Une erreur inattendue empêche d'afficher l'historique.
final class HistoriqueErreur extends HistoriquePasseurState {
  const HistoriqueErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
