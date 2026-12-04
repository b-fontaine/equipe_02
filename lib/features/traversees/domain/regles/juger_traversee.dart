// Règle métier pure : jugement d'une traversée (règles 1 à 6, niveau 1).
// Aucune dépendance à l'aléa, à l'horloge ou à la base : même lune, même jugement.
import '../entities/issue_traversee.dart';
import '../entities/passeur.dart';
import '../entities/route_brume.dart';
import '../entities/traversee.dart';

/// Erreur métier levée quand le jugement est refusé (`passeur_epuise`, `eclat_invalide`).
class JugementRefuse implements Exception {
  const JugementRefuse({required this.code, required this.message});

  final String code;
  final String message;

  @override
  String toString() => message;
}

/// Rang correspondant au [renom] cumulé (seuils : 0, 100, 300, 600, 1000).
int rangPourRenom(int renom) {
  if (renom >= 1000) return 5;
  if (renom >= 600) return 4;
  if (renom >= 300) return 3;
  if (renom >= 100) return 2;
  return 1;
}

/// Applique les 6 sous-règles du jugement d'une traversée dans l'ordre fixé.
Traversee jugerTraversee(Passeur passeur, RouteBrume route, int eclat) {
  // Règle 1 : passeur épuisé.
  if (passeur.souffleActuel == 0) {
    throw const JugementRefuse(
      code: 'passeur_epuise',
      message: 'Le passeur est épuisé (0 souffle) et doit se reposer.',
    );
  }

  // Règle 2 : validation de l'éclat et lunes franches.
  if (eclat < 1 || eclat > 20) {
    throw const JugementRefuse(
      code: 'eclat_invalide',
      message: 'L’éclat de la lune doit être un entier entre 1 et 20.',
    );
  }

  // Règle 3 : total et passage.
  final aptitude = passeur.voie.aptitudePour(route.nature);
  final total = eclat + aptitude + passeur.rang;
  final IssueTraversee issue;
  if (eclat == 20) {
    issue = IssueTraversee.tenuePleineLune;
  } else if (eclat == 1) {
    issue = IssueTraversee.rompueLuneNoire;
  } else if (total >= route.peril) {
    issue = IssueTraversee.tenue;
  } else {
    issue = IssueTraversee.rompue;
  }

  // Règle 4 : usure du souffle (plancher à 0).
  final perteTheorique = switch (issue) {
    IssueTraversee.tenue || IssueTraversee.tenuePleineLune => 0,
    IssueTraversee.rompue => route.usure,
    IssueTraversee.rompueLuneNoire => 2 * route.usure,
  };
  final soufflePerdu = perteTheorique > passeur.souffleActuel
      ? passeur.souffleActuel
      : perteTheorique;
  final souffleApresUsure = passeur.souffleActuel - soufflePerdu;

  // Règle 5 : renom gagné.
  final renomGagne = switch (issue) {
    IssueTraversee.tenue => route.renomPromis,
    IssueTraversee.tenuePleineLune => route.renomPromis * 3 ~/ 2,
    IssueTraversee.rompue ||
    IssueTraversee.rompueLuneNoire => route.renomPromis ~/ 4,
  };
  final nouveauRenom = passeur.renom + renomGagne;

  // Règle 6 : changement de rang et gain de souffle.
  final rangCalcule = rangPourRenom(nouveauRenom);
  final rangApres = rangCalcule > passeur.rang ? rangCalcule : passeur.rang;
  final rangsGagnes = rangApres - passeur.rang;
  final souffleApres = souffleApresUsure == 0
      ? 0
      : souffleApresUsure + rangsGagnes * passeur.voie.gainSouffleParRang;

  final passeurApres = passeur.copyWith(
    rang: rangApres,
    renom: nouveauRenom,
    souffleActuel: souffleApres,
  );

  return Traversee(
    passeur: passeur,
    passeurApres: passeurApres,
    route: route,
    eclat: eclat,
    total: total,
    issue: issue,
    soufflePerdu: soufflePerdu,
    renomGagne: renomGagne,
    rangAvant: passeur.rang,
    rangApres: rangApres,
  );
}
