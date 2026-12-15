// Page 1 : choix d'un passeur (grille de cartes avec portrait, stats et sélection).
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/selecteur_de_role.dart';
import '../domain/entities/passeur.dart';
import 'choix_route_page.dart';
import 'donnees_demo.dart';
import 'fiche_passeur_page.dart';
import 'traversees_cubit.dart';
import 'traversees_state.dart';

class TraverseesPage extends StatelessWidget {
  const TraverseesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comptoir des Passeurs'),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      body: BlocBuilder<TraverseesCubit, TraverseesState>(
        builder: (context, state) {
          final passeurs = state is TraverseesPret
              ? state.passeurs
              : passeursDemo;

          return Align(
            alignment: .topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(
                padding: const .all(16),
                children: [
                  Text(
                    'Choisir un passeur',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sélectionnez un guide du comptoir pour préparer sa traversée.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final passeur in passeurs)
                        SizedBox(
                          width: 280,
                          child: _CartePasseur(passeur: passeur),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CartePasseur extends StatelessWidget {
  const _CartePasseur({required this.passeur});

  final Passeur passeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seuil = prochainSeuilRenom(passeur.rang);
    final progression = (passeur.renom / seuil).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const .all(14),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              children: [
                // Case dédiée au portrait du passeur.
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    iconeVoie(passeur.voie),
                    color: theme.colorScheme.onPrimaryContainer,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(passeur.nom, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Rang ${passeur.rang}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Affinité : ${libelleAffinite(passeur.voie)}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Renommée : ${passeur.renom}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'XP : ${passeur.renom} / $seuil · '
              'Souffle : ${passeur.souffleActuel}/${passeur.souffleMaximum}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: progression),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: passeur.estEpuise
                  ? OutlinedButton(
                      onPressed: () {
                        context.read<TraverseesCubit>().accorderRepos(passeur);
                      },
                      child: const Text('Épuisé · Accorder un repos'),
                    )
                  : FilledButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ChoixRoutePage(passeur: passeur),
                          ),
                        );
                      },
                      child: const Text('Sélectionner ce personnage'),
                    ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: Key('fiche_${passeur.nom}'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => FichePasseurPage(nomPasseur: passeur.nom),
                    ),
                  );
                },
                child: const Text('Fiche du guide'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
