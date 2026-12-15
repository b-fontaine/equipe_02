// Fiche détaillée d'un passeur (dont Hécate) : statistiques, routes et trace des trajets.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/entities/issue_traversee.dart';
import '../domain/entities/nature_peril.dart';
import '../domain/entities/passeur.dart';
import '../domain/entities/route_brume.dart';
import '../domain/entities/traversee.dart';
import 'donnees_demo.dart';
import 'lancer_de_page.dart';
import 'traversees_cubit.dart';
import 'traversees_state.dart';

class FichePasseurPage extends StatelessWidget {
  const FichePasseurPage({super.key, required this.nomPasseur});

  final String nomPasseur;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Fiche de $nomPasseur')),
      body: BlocBuilder<TraverseesCubit, TraverseesState>(
        builder: (context, state) {
          final passeurs = state is TraverseesPret
              ? state.passeurs
              : passeursDemo;
          final passeur = passeurs.firstWhere(
            (p) => p.nom == nomPasseur,
            orElse: () => passeurs.first,
          );
          final historique = state is TraverseesPret
              ? state.historique
                    .where((t) => t.passeur.nom == passeur.nom)
                    .toList()
              : const <Traversee>[];

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _BlocIdentitePasseur(passeur: passeur),
                    const SizedBox(height: 16),
                    _BlocRoutes(passeur: passeur),
                    const SizedBox(height: 16),
                    _BlocHistorique(passeur: passeur, historique: historique),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BlocIdentitePasseur extends StatelessWidget {
  const _BlocIdentitePasseur({required this.passeur});

  final Passeur passeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seuil = prochainSeuilRenom(passeur.rang);
    final progRenom = passeur.rang >= 5
        ? 1.0
        : (passeur.renom / seuil).clamp(0.0, 1.0);
    final progSouffle = passeur.souffleMaximum > 0
        ? (passeur.souffleActuel / passeur.souffleMaximum).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      key: const Key('fiche_identite_passeur'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(passeur.nom, style: theme.textTheme.headlineSmall),
                      Text(
                        '${libelleAffinite(passeur.voie)} · Rang ${passeur.rang} / 5',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (passeur.estEpuise)
                  Chip(
                    backgroundColor: theme.colorScheme.errorContainer,
                    label: Text(
                      'Épuisé',
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final nature in NaturePeril.values)
                  Chip(
                    label: Text(
                      '${libelleNature(nature)} : +${passeur.voie.aptitudePour(nature)}',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Souffle : ${passeur.souffleActuel} / ${passeur.souffleMaximum}',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: progSouffle),
            const SizedBox(height: 12),
            Text(
              passeur.rang >= 5
                  ? 'Renom : ${passeur.renom} (Rang maximal atteint)'
                  : 'Renom : ${passeur.renom} / $seuil (prochain rang)',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: progRenom),
            if (passeur.souffleActuel < passeur.souffleMaximum) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    context.read<TraverseesCubit>().accorderRepos(passeur);
                  },
                  icon: const Icon(Icons.nights_stay_outlined),
                  label: const Text('Accorder un repos'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BlocRoutes extends StatelessWidget {
  const _BlocRoutes({required this.passeur});

  final Passeur passeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Les Routes', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        if (passeur.estEpuise)
          Text(
            'À 0 de souffle, ${passeur.nom} est épuisé et ne peut plus partir sans un repos.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          )
        else
          Text(
            'Choisissez une route pour lancer le dé et juger la traversée.',
            style: theme.textTheme.bodyMedium,
          ),
        const SizedBox(height: 10),
        for (final route in routesDemo) ...[
          _CarteRouteFiche(passeur: passeur, route: route),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _CarteRouteFiche extends StatelessWidget {
  const _CarteRouteFiche({required this.passeur, required this.route});

  final Passeur passeur;
  final RouteBrume route;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final aptitude = passeur.voie.aptitudePour(route.nature);
    final bonusTotal = aptitude + passeur.rang;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(route.titre, style: theme.textTheme.titleMedium),
                ),
                Text(
                  '${libelleNature(route.nature)} · Péril ${route.peril}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Bonus : +$bonusTotal (+$aptitude voie, +${passeur.rang} rang) · '
              'Usure : -${route.usure} souffle · '
              'Renom : +${route.renomPromis} (+${route.renomPromis ~/ 4} si échec)',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: passeur.estEpuise
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              LancerDePage(passeur: passeur, route: route),
                        ),
                      );
                    },
              child: const Text('Tenter la traversée'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlocHistorique extends StatelessWidget {
  const _BlocHistorique({required this.passeur, required this.historique});

  final Passeur passeur;
  final List<Traversee> historique;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trace des trajets (${historique.length})',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (historique.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Aucune traversée enregistrée pour ${passeur.nom}.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          )
        else
          for (final t in historique) ...[
            _CarteTraceTraversee(traversee: t),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _CarteTraceTraversee extends StatelessWidget {
  const _CarteTraceTraversee({required this.traversee});

  final Traversee traversee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tenue =
        traversee.issue == IssueTraversee.tenue ||
        traversee.issue == IssueTraversee.tenuePleineLune;

    return Card(
      color: tenue
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${libelleIssue(traversee.issue)} · ${traversee.route.titre}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: tenue
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Éclat ${traversee.eclat} · Total ${traversee.total} vs péril ${traversee.route.peril} · '
              '+${traversee.renomGagne} renom · '
              '${traversee.soufflePerdu == 0 ? 'aucune usure' : '-${traversee.soufflePerdu} souffle'} · '
              'Rang ${traversee.rangAvant} → ${traversee.rangApres}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: tenue
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onErrorContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
