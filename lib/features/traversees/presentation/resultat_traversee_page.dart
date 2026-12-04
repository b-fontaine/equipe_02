// Page 4 : résultats de la traversée, récompenses et retour à la page de choix du passeur.
import 'package:material_ui/material_ui.dart';

import '../domain/entities/issue_traversee.dart';
import '../domain/entities/traversee.dart';
import 'donnees_demo.dart';

class ResultatTraverseePage extends StatelessWidget {
  const ResultatTraverseePage({super.key, required this.traversee});

  final Traversee traversee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tenue =
        traversee.issue == IssueTraversee.tenue ||
        traversee.issue == IssueTraversee.tenuePleineLune;
    final passeurAvant = traversee.passeur;
    final passeurApres = traversee.passeurApres;
    final route = traversee.route;
    final aptitude = passeurAvant.voie.aptitudePour(route.nature);
    final aMonteDeRang = traversee.rangApres > traversee.rangAvant;

    return Scaffold(
      appBar: AppBar(title: const Text('Résultats de la traversée')),
      body: Align(
        alignment: .topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const .all(16),
            children: [
              Card(
                key: const Key('verdict_traversee'),
                color: tenue
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const .all(16),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        '${libelleIssue(traversee.issue)} · '
                        'Total ${traversee.total}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: tenue
                              ? theme.colorScheme.onPrimaryContainer
                              : theme.colorScheme.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${traversee.eclat} (éclat) + $aptitude (aptitude) '
                        '+ ${passeurAvant.rang} (rang) = ${traversee.total} '
                        '${tenue ? '≥' : '<'} ${route.peril} (péril)',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: tenue
                              ? theme.colorScheme.onPrimaryContainer
                              : theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const .all(16),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        'Récompenses et bilan de ${passeurApres.nom}',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text('Gain de renom / XP : +${traversee.renomGagne}'),
                      Text(
                        'Renom total : ${passeurApres.renom} '
                        '(rang ${traversee.rangAvant} → ${traversee.rangApres})',
                      ),
                      if (aMonteDeRang)
                        Padding(
                          padding: const .only(top: 6),
                          child: Text(
                            'Montée de rang ! Bonus de réussite +1 par rang '
                            'et +${passeurApres.voie.gainSouffleParRang} souffle max par rang.',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        'Souffle : ${passeurApres.souffleActuel}/'
                        '${passeurApres.souffleMaximum} '
                        '(${traversee.soufflePerdu == 0 ? 'aucune usure' : '-${traversee.soufflePerdu} usure'})',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('Finish'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
