// Page 2 : choix d'une traversée (route) avec difficulté adaptée au passeur choisi.
import 'package:material_ui/material_ui.dart';

import '../domain/entities/passeur.dart';
import '../domain/entities/route_brume.dart';
import 'donnees_demo.dart';
import 'lancer_de_page.dart';

class ChoixRoutePage extends StatelessWidget {
  const ChoixRoutePage({super.key, required this.passeur});

  final Passeur passeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Choisir une traversée')),
      body: Align(
        alignment: .topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const .all(16),
            children: [
              Card(
                color: theme.colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const .all(12),
                  child: Text(
                    'Passeur : ${passeur.nom} · '
                    '${libelleVoie(passeur.voie)} (rang ${passeur.rang}) · '
                    'Souffle ${passeur.souffleActuel}/${passeur.souffleMaximum}',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (final route in routesDemo) ...[
                _CarteRoute(passeur: passeur, route: route),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CarteRoute extends StatelessWidget {
  const _CarteRoute({required this.passeur, required this.route});

  final Passeur passeur;
  final RouteBrume route;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final aptitude = passeur.voie.aptitudePour(route.nature);
    final bonusTotal = aptitude + passeur.rang;
    final jetMinimal = (route.peril - bonusTotal).clamp(1, 20);
    final difficulte = _libelleDifficulte(jetMinimal);

    return Card(
      child: Padding(
        padding: const .all(14),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(route.titre, style: theme.textTheme.titleMedium),
                ),
                Text(
                  libelleNature(route.nature),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Péril : ${route.peril} · '
              'Bonus de ${passeur.nom} : +$bonusTotal '
              '(aptitude +$aptitude, rang +${passeur.rang})',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Difficulté estimée : $difficulte (éclat minimal requis : $jetMinimal / 20)',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Récompenses : +${route.renomPromis} renom en cas de réussite '
              '(+${route.renomPromis ~/ 4} sinon) · Usure : -${route.usure} souffle',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        LancerDePage(passeur: passeur, route: route),
                  ),
                );
              },
              child: const Text('Choisir la traversée'),
            ),
          ],
        ),
      ),
    );
  }

  String _libelleDifficulte(int jetMinimal) {
    if (jetMinimal <= 7) return 'Favorable';
    if (jetMinimal <= 13) return 'Modérée';
    return 'Ardue';
  }
}
