// Définition drift de la table `passeurs` : noms de table et de colonnes en ASCII snake_case.
// Une contrainte CHECK cite sa propre colonne : c'est l'écriture prévue par drift.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

/// Une ligne de la table `passeurs` (nom distinct de l'entité `Passeur` du domaine).
@DataClassName('PasseurLigne')
class Passeurs extends Table {
  @override
  String get tableName => 'passeurs';

  IntColumn get id => integer().autoIncrement()();

  /// Pseudonyme fictif, unique, de 1 à 40 caractères.
  TextColumn get pseudonyme =>
      text().unique().check(pseudonyme.length.isBetweenValues(1, 40))();

  /// Code de la voie (`veneur`, `pisteur`, `lanternier`, `heraut`).
  TextColumn get voie => text()();

  IntColumn get rang => integer().check(rang.isBetweenValues(1, 5))();

  IntColumn get renom => integer().check(renom.isBiggerOrEqualValue(0))();

  /// Souffle actuel, colonne `souffle_actuel`, jamais négatif.
  IntColumn get souffleActuel =>
      integer().check(souffleActuel.isBiggerOrEqualValue(0))();

  /// Identifiant de l'utilisateur propriétaire de la fiche, colonne `proprietaire_id`.
  TextColumn get proprietaireId => text().nullable()();
}
