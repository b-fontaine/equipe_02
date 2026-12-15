// Données de démonstration et libellés d'affichage (couche presentation uniquement).
import 'package:material_ui/material_ui.dart';

import '../domain/entities/issue_traversee.dart';
import '../domain/entities/nature_peril.dart';
import '../domain/entities/passeur.dart';
import '../domain/entities/route_brume.dart';
import '../domain/entities/voie.dart';

const passeursDemo = [
  Passeur(
    nom: 'Kaelen des Brumes',
    voie: Voie.veneur,
    rang: 1,
    renom: 0,
    souffleActuel: 30,
    proprietaire: 'pseudo-demo-1',
  ),
  Passeur(
    nom: 'Sorenne du Gué',
    voie: Voie.pisteur,
    rang: 1,
    renom: 40,
    souffleActuel: 22,
    proprietaire: 'pseudo-demo-2',
  ),
  Passeur(
    nom: 'Maelis la Veilleuse',
    voie: Voie.lanternier,
    rang: 1,
    renom: 65,
    souffleActuel: 16,
    proprietaire: 'pseudo-demo-3',
  ),
  Passeur(
    nom: 'Tarek du Pont-Gris',
    voie: Voie.heraut,
    rang: 1,
    renom: 20,
    souffleActuel: 24,
    proprietaire: 'pseudo-demo-4',
  ),
  Passeur(
    nom: 'Hécate',
    voie: Voie.lanternier,
    rang: 1,
    renom: 0,
    souffleActuel: 16,
    proprietaire: 'pseudo-demo-5',
  ),
];

const routesDemo = [
  RouteBrume(
    titre: 'Col des Crocs-Cendrés',
    nature: NaturePeril.bete,
    peril: 17,
    usure: 6,
    renomPromis: 100,
  ),
  RouteBrume(
    titre: 'Sentier des Éboulis',
    nature: NaturePeril.terrain,
    peril: 15,
    usure: 5,
    renomPromis: 90,
  ),
  RouteBrume(
    titre: 'Marais aux Faux-Feux',
    nature: NaturePeril.mirage,
    peril: 16,
    usure: 7,
    renomPromis: 110,
  ),
  RouteBrume(
    titre: 'Péage du Pont-Vieil',
    nature: NaturePeril.faction,
    peril: 10,
    usure: 4,
    renomPromis: 80,
  ),
];

String libelleVoie(Voie voie) => switch (voie) {
  Voie.veneur => 'Veneur',
  Voie.pisteur => 'Pisteur',
  Voie.lanternier => 'Lanternier',
  Voie.heraut => 'Héraut',
};

String libelleAffinite(Voie voie) => switch (voie) {
  Voie.veneur => 'Veneur · Bêtes (+5)',
  Voie.pisteur => 'Pisteur · Terrain (+5)',
  Voie.lanternier => 'Lanternier · Mirages (+5)',
  Voie.heraut => 'Héraut · Factions (+5)',
};

IconData iconeVoie(Voie voie) => switch (voie) {
  Voie.veneur => Icons.pets,
  Voie.pisteur => Icons.terrain,
  Voie.lanternier => Icons.light_mode,
  Voie.heraut => Icons.campaign,
};

String libelleNature(NaturePeril nature) => switch (nature) {
  NaturePeril.bete => 'Bête',
  NaturePeril.terrain => 'Terrain',
  NaturePeril.mirage => 'Mirage',
  NaturePeril.faction => 'Faction',
};

String libelleIssue(IssueTraversee issue) => switch (issue) {
  IssueTraversee.tenue => 'Passage tenu',
  IssueTraversee.rompue => 'Passage rompu',
  IssueTraversee.tenuePleineLune => 'Passage tenu (pleine cendrelune)',
  IssueTraversee.rompueLuneNoire => 'Passage rompu (lune noire)',
};

int prochainSeuilRenom(int rang) => switch (rang) {
  1 => 100,
  2 => 300,
  3 => 600,
  4 => 1000,
  _ => 1000,
};
