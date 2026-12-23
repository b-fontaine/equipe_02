import '../entities/traversee.dart';

class StatistiquesTraversees {
  const StatistiquesTraversees({required this.jugements, required this.tenus});

  final int jugements;
  final int tenus;

  int get tauxDeReussite =>
      jugements == 0 ? 0 : (100 * tenus / jugements).round();
}

StatistiquesTraversees statistiques(Iterable<Traversee> traversees) {
  var jugements = 0;
  var tenus = 0;
  for (final traversee in traversees) {
    jugements++;
    if (traversee.issue.estTenue) tenus++;
  }
  return StatistiquesTraversees(jugements: jugements, tenus: tenus);
}
