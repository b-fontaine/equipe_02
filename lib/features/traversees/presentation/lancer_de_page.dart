// Page 3 : lancer de dé (éclat de la lune) et calcul de réussite.
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/entities/issue_traversee.dart';
import '../domain/entities/passeur.dart';
import '../domain/entities/route_brume.dart';
import '../domain/entities/traversee.dart';
import 'donnees_demo.dart';
import 'resultat_traversee_page.dart';
import 'traversees_cubit.dart';

class LancerDePage extends StatefulWidget {
  const LancerDePage({super.key, required this.passeur, required this.route});

  final Passeur passeur;
  final RouteBrume route;

  @override
  State<LancerDePage> createState() => _LancerDePageState();
}

class _LancerDePageState extends State<LancerDePage> {
  final _aleatoire = Random();
  final _controleurEclat = TextEditingController(text: '11');
  Traversee? _traversee;
  String? _erreur;

  @override
  void dispose() {
    _controleurEclat.dispose();
    super.dispose();
  }

  Future<void> _lancerLeDe() async {
    final eclat = _aleatoire.nextInt(20) + 1;
    _controleurEclat.text = '$eclat';
    await _juger(eclat);
  }

  Future<void> _jugerDepuisSaisie() async {
    final eclat = int.tryParse(_controleurEclat.text.trim());
    if (eclat == null || eclat < 1 || eclat > 20) {
      setState(() => _erreur = 'Saisissez un éclat entre 1 et 20.');
      return;
    }
    await _juger(eclat);
  }

  Future<void> _juger(int eclat) async {
    final resultat = await context.read<TraverseesCubit>().jugerPour(
      passeur: widget.passeur,
      route: widget.route,
      eclat: eclat,
    );
    if (!mounted) return;
    setState(() {
      _erreur = null;
      _traversee = resultat;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final aptitude = widget.passeur.voie.aptitudePour(widget.route.nature);
    final traversee = _traversee;

    return Scaffold(
      appBar: AppBar(title: const Text('Lancer de dé')),
      body: Align(
        alignment: .topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const .all(16),
            children: [
              Card(
                color: theme.colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const .all(14),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        '${widget.passeur.nom} · '
                        '${libelleVoie(widget.passeur.voie)} '
                        '(rang ${widget.passeur.rang})',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Route : ${widget.route.titre} '
                        '(${libelleNature(widget.route.nature)}, '
                        'péril ${widget.route.peril})',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Formule : éclat + $aptitude (aptitude) '
                        '+ ${widget.passeur.rang} (rang) ≥ ${widget.route.peril}',
                        style: theme.textTheme.bodySmall,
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
                      TextField(
                        key: const Key('champ_eclat'),
                        controller: _controleurEclat,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Éclat de la lune (1 à 20)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      if (_erreur != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _erreur!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: _lancerLeDe,
                            child: const Text('Lancer le dé (1–20)'),
                          ),
                          OutlinedButton(
                            onPressed: _jugerDepuisSaisie,
                            child: const Text('Calculer avec cet éclat'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (traversee != null) ...[
                const SizedBox(height: 16),
                Card(
                  key: const Key('apercu_jet'),
                  color: traversee.issue == IssueTraversee.tenue
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const .all(16),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          'Dé obtenu : ${traversee.eclat} · '
                          'Total : ${traversee.total} '
                          '(${libelleIssue(traversee.issue)})',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: traversee.issue == IssueTraversee.tenue
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    ResultatTraverseePage(traversee: traversee),
                              ),
                            );
                          },
                          child: const Text('Résultats'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
