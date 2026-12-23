// Règle pure du jugement d'une traversée : aucun aléa, aucune horloge, aucune base.
// Même lune, même jugement : l'éclat arrive en paramètre.
import 'dart:math';

import '../../../../core/domain/erreur_metier.dart';
import '../../../passeurs/domain/entities/passeur.dart';
import '../../../passeurs/domain/regles/rang.dart';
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
  final souffleApresUsure = passeur.souffleActuel - soufflePerdu;
  // Règle 5 : renom gagné, cumulé au renom du passeur.
  final renomGagne = switch (issue) {
    IssueTraversee.tenue => route.renomPromis,
    IssueTraversee.tenuePleineLune => route.renomPromis * 3 ~/ 2,
    IssueTraversee.rompue ||
    IssueTraversee.rompueLuneNoire => route.renomPromis ~/ 4,
  };
  final renom = passeur.renom + renomGagne;
  // Règle 6 : le rang suit le renom et ne baisse jamais ; chaque rang gagné ajoute le gain
  // de souffle de la voie, sauf à un passeur épuisé, qui doit d'abord se reposer.
  final rang = max(passeur.rang, rangPourRenom(renom));
  final gainDeSouffle = souffleApresUsure == 0
      ? 0
      : (rang - passeur.rang) * passeur.voie.gainSouffleParRang;
  return Jugement(
    total: total,
    issue: issue,
    soufflePerdu: soufflePerdu,
    renomGagne: renomGagne,
    passeurApres: passeur.copyWith(
      rang: rang,
      renom: renom,
      souffleActuel: souffleApresUsure + gainDeSouffle,
    ),
  );
}
