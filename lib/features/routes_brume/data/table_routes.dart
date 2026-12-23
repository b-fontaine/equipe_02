// Définition drift de la table `routes` : noms de table et de colonnes en ASCII snake_case.
// Une contrainte CHECK cite sa propre colonne : c'est l'écriture prévue par drift.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

/// Une ligne de la table `routes` (nom distinct de l'entité `RouteBrume` du domaine).
@DataClassName('RouteLigne')
class Routes extends Table {
  @override
  String get tableName => 'routes';

  IntColumn get id => integer().autoIncrement()();

  /// Code de la nature du péril (`bete`, `terrain`, `mirage`, `faction`).
  TextColumn get nature => text()();

  /// Total à atteindre pour tenir le passage, au moins 1.
  IntColumn get peril => integer().check(peril.isBiggerOrEqualValue(1))();

  /// Souffle perdu quand le passage est rompu, jamais négatif.
  IntColumn get usure => integer().check(usure.isBiggerOrEqualValue(0))();

  /// Renom promis, colonne `renom_promis`, jamais négatif.
  IntColumn get renomPromis =>
      integer().check(renomPromis.isBiggerOrEqualValue(0))();
}
