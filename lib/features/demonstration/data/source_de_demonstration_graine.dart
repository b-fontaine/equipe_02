// Source de démonstration à graine fixe : mêmes passeurs, routes et traversées à chaque chargement.
// L'aléa vit ici, dans la couche data : le domaine reçoit un plan tout fait. Tout est fictif.
import 'dart:math';

import '../../passeurs/domain/entities/voie.dart';
import '../../routes_brume/domain/entities/nature_peril.dart';
import '../../routes_brume/domain/entities/route_brume.dart';
import '../domain/entities/plan_de_demonstration.dart';
import '../domain/services/source_de_demonstration.dart';

class SourceDeDemonstrationGraine implements SourceDeDemonstration {
  SourceDeDemonstrationGraine({this.graine = graineParDefaut});

  /// Graine du jeu de démonstration officiel.
  static const graineParDefaut = 20261223;

  static const _passeurs = 60;
  static const _routes = 30;
  static const _saisons = 3;
  static const _traverseesParSaison = 200;
  static const _joursParSaison = 120;

  static const _betes = [
    'Corbeau',
    'Renard',
    'Hibou',
    'Lynx',
    'Héron',
    'Faucon',
    'Loutre',
    'Blaireau',
    'Martre',
    'Cerf',
    'Sanglier',
    'Lièvre',
  ];
  static const _qualites = [
    'gris',
    'pâle',
    'brumeux',
    'cendré',
    'argenté',
    'sombre',
    'vif',
    'tenace',
    'discret',
    'ancien',
    'clair',
    'lent',
    'rude',
    'fin',
    'calme',
  ];

  final int graine;

  @override
  PlanDeDemonstration creer() {
    final hasard = Random(graine);
    final passeurs = [
      for (var i = 0; i < _passeurs; i++)
        PasseurDemo(
          pseudonyme:
              '${_betes[hasard.nextInt(_betes.length)]}-'
              '${_qualites[hasard.nextInt(_qualites.length)]}-'
              '${(i + 1).toString().padLeft(2, '0')}',
          voie: Voie.values[i % Voie.values.length],
          proprietaireId: i == 0 ? 'pseudo-demo-1' : null,
        ),
    ];
    final routes = [
      for (var i = 0; i < _routes; i++)
        RouteBrume(
          nature: NaturePeril.values[i % NaturePeril.values.length],
          peril: 8 + hasard.nextInt(23),
          usure: 1 + hasard.nextInt(8),
          renomPromis: 5 * (1 + hasard.nextInt(12)),
        ),
    ];
    final traversees = <TraverseeDemo>[
      for (var saison = 0; saison < _saisons; saison++)
        ...(<TraverseeDemo>[
          for (var i = 0; i < _traverseesParSaison; i++)
            TraverseeDemo(
              indexPasseur: hasard.nextInt(_passeurs),
              indexRoute: hasard.nextInt(_routes),
              eclat: 1 + hasard.nextInt(20),
              jugeLe: DateTime.utc(
                2026,
                1 + 4 * saison,
                1 + hasard.nextInt(_joursParSaison),
                hasard.nextInt(24),
              ),
            ),
        ]..sort((a, b) => a.jugeLe.compareTo(b.jugeLe))),
    ];
    return PlanDeDemonstration(
      passeurs: passeurs,
      routes: routes,
      traversees: traversees,
    );
  }
}
