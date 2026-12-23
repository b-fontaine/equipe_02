// États du chargement du jeu de démonstration.
import 'package:equatable/equatable.dart';

import '../domain/usecases/charger_jeu_de_demonstration.dart';

sealed class DemonstrationState extends Equatable {
  const DemonstrationState();

  @override
  List<Object?> get props => [];
}

/// Rien n'a encore été demandé.
final class DemonstrationAucune extends DemonstrationState {
  const DemonstrationAucune();
}

/// Le plan est en train d'être joué.
final class DemonstrationEnCours extends DemonstrationState {
  const DemonstrationEnCours();
}

/// Le jeu est chargé : voici ce qui a été créé.
final class DemonstrationChargee extends DemonstrationState {
  const DemonstrationChargee(this.resume);

  final ResumeDemonstration resume;

  @override
  List<Object?> get props => [resume];
}

/// Le chargement n'a pas eu lieu : accès refusé, registre non vide ou erreur.
final class DemonstrationRefusee extends DemonstrationState {
  const DemonstrationRefusee(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
