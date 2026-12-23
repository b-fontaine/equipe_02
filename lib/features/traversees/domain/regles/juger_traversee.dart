// Règle pure du jugement d'une traversée : aucun aléa, aucune horloge, aucune base.
// Même lune, même jugement : l'éclat arrive en paramètre.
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
  // Règle 3 : total = éclat + aptitude de la voie + rang ; tenu si total >= péril.
  final total = eclat + aptitudePour(passeur.voie, route.nature) + passeur.rang;
  final issue = total >= route.peril
      ? IssueTraversee.tenue
      : IssueTraversee.rompue;
  return Jugement(
    total: total,
    issue: issue,
    soufflePerdu: 0,
    renomGagne: 0,
    passeurApres: passeur,
  );
}
