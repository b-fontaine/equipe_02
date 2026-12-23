// États du bandeau « À surveiller » : ce que le registre doit afficher.
import 'package:equatable/equatable.dart';

import '../domain/entities/surveillance.dart';

sealed class SurveillanceState extends Equatable {
  const SurveillanceState();

  @override
  List<Object?> get props => [];
}

/// La surveillance est en cours de lecture.
final class SurveillanceChargement extends SurveillanceState {
  const SurveillanceChargement();
}

/// Les épuisés et les passeurs proches d'un nouveau rang sont connus.
final class SurveillancePrete extends SurveillanceState {
  const SurveillancePrete(this.surveillance);

  final Surveillance surveillance;

  @override
  List<Object?> get props => [surveillance];
}

/// Une erreur inattendue empêche d'afficher le bandeau.
final class SurveillanceErreur extends SurveillanceState {
  const SurveillanceErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
