// Contrat de la source d'un jeu de démonstration : le domaine ne tire aucun aléa lui-même.
import '../entities/plan_de_demonstration.dart';

abstract interface class SourceDeDemonstration {
  /// Le plan du jeu : toujours le même pour une même source.
  PlanDeDemonstration creer();
}
