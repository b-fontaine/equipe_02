// Règle pure du jugement d'une traversée : aucun aléa, aucune horloge, aucune base.
// Même lune, même jugement : l'éclat arrive en paramètre.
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
  return Jugement(
    total: total,
    issue: issue,
    soufflePerdu: 0,
    renomGagne: 0,
    passeurApres: passeur,
  );
}
