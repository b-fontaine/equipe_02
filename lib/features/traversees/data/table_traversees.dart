// Définition drift de la table `traversees` : noms de table et de colonnes en ASCII snake_case.
// Une contrainte CHECK cite sa propre colonne : c'est l'écriture prévue par drift.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import '../../passeurs/data/table_passeurs.dart';
import '../../routes_brume/data/table_routes.dart';

/// Une ligne de la table `traversees` (nom distinct de l'entité `Traversee` du domaine).
@DataClassName('TraverseeLigne')
class Traversees extends Table {
  @override
  String get tableName => 'traversees';

  IntColumn get id => integer().autoIncrement()();

  /// Passeur jugé, colonne `passeur_id` : effacer le passeur efface ses traversées.
  IntColumn get passeurId =>
      integer().references(Passeurs, #id, onDelete: KeyAction.cascade)();

  /// Route traversée, colonne `route_id`.
  IntColumn get routeId => integer().references(Routes, #id)();

  /// Éclat de la lune, de 1 à 20.
  IntColumn get eclat => integer().check(eclat.isBetweenValues(1, 20))();

  IntColumn get total => integer()();

  /// Code de l'issue (`tenue`, `rompue`, `tenue_pleine_lune`, `rompue_lune_noire`).
  TextColumn get issue => text()();

  /// Souffle perdu, colonne `souffle_perdu`, jamais négatif.
  IntColumn get soufflePerdu =>
      integer().check(soufflePerdu.isBiggerOrEqualValue(0))();

  /// Renom gagné, colonne `renom_gagne`, jamais négatif.
  IntColumn get renomGagne =>
      integer().check(renomGagne.isBiggerOrEqualValue(0))();

  /// Rang avant la traversée, colonne `rang_avant`, de 1 à 5.
  IntColumn get rangAvant => integer().check(rangAvant.isBetweenValues(1, 5))();

  /// Rang après la traversée, colonne `rang_apres`, de 1 à 5.
  IntColumn get rangApres => integer().check(rangApres.isBetweenValues(1, 5))();

  /// Instant du jugement, colonne `juge_le`, stocké en UTC.
  DateTimeColumn get jugeLe => dateTime()();
}
