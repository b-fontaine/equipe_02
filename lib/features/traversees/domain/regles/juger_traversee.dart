// Règle pure du jugement d'une traversée : aucun aléa, aucune horloge, aucune base.
// Même lune, même jugement : l'éclat arrive en paramètre.
import 'dart:math';

import '../../../../core/domain/erreur_metier.dart';
import '../../../passeurs/domain/entities/passeur.dart';
import '../../../routes_brume/domain/entities/route_brume.dart';
import '../entities/issue_traversee.dart';
import '../entities/jugement.dart';
import 'aptitude.dart';

/// Juge la traversée de [passeur] sur [route] pour un [eclat] de lune donné.
Jugement jugerTraversee({
  required Passeur passeur,
  required RouteBrume route,
  required int eclat,
}) {
  // Règle 1 : un passeur épuisé (0 souffle) ne peut pas être jugé.
  if (passeur.souffleActuel == 0) {
    throw const ErreurMetier(
      code: 'passeur_epuise',
      message: 'Le passeur est épuisé (0 souffle) et doit se reposer.',
    );
  }
  // Règle 2 : l'éclat est un entier de 1 à 20.
  if (eclat < 1 || eclat > 20) {
    throw const ErreurMetier(
      code: 'eclat_invalide',
      message: 'L’éclat de la lune doit être un entier de 1 à 20.',
    );
  }
  // Règle 3 : total = éclat + aptitude de la voie + rang ; tenu si total >= péril.
  final total = eclat + aptitudePour(passeur.voie, route.nature) + passeur.rang;
  // Règle 2 : les lunes franches décident de l'issue, quel que soit le total.
  final issue = switch (eclat) {
    20 => IssueTraversee.tenuePleineLune,
    1 => IssueTraversee.rompueLuneNoire,
    _ when total >= route.peril => IssueTraversee.tenue,
    _ => IssueTraversee.rompue,
  };
  // Règle 4 : usure du souffle, nulle si le passage est tenu, doublée par la lune noire,
  // avec un plancher à 0.
  final usure = switch (issue) {
    IssueTraversee.tenue || IssueTraversee.tenuePleineLune => 0,
    IssueTraversee.rompue => route.usure,
    IssueTraversee.rompueLuneNoire => 2 * route.usure,
  };
  final soufflePerdu = min(usure, passeur.souffleActuel);
  return Jugement(
    total: total,
    issue: issue,
    soufflePerdu: soufflePerdu,
    renomGagne: 0,
    passeurApres: passeur.copyWith(
      souffleActuel: passeur.souffleActuel - soufflePerdu,
    ),
  );
}
