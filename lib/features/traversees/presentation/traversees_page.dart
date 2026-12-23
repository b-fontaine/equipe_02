// Écran des traversées : juger une traversée (passeur, route, éclat de la lune) et lire l'historique.
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/lexique.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import '../../../core/presentation/theme/composants_lunaires.dart';
import '../../../core/presentation/theme/theme_lunaire.dart';
import '../domain/regles/statistiques.dart';
import 'traversees_cubit.dart';
import 'traversees_state.dart';

class TraverseesPage extends StatelessWidget {
  const TraverseesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const InsigneLune(),
        title: const Text(Lexique.titreTraversees),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      body: BlocConsumer<TraverseesCubit, TraverseesState>(
        listenWhen: (avant, apres) =>
            apres is TraverseesPret && apres.alerte != null,
        listener: (context, state) {
          if (state case TraverseesPret(alerte: final message?)) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) => switch (state) {
          TraverseesChargement() => const Center(
            child: CircularProgressIndicator(),
          ),
          TraverseesErreur(:final message) => Center(child: Text(message)),
          TraverseesPret() => _Contenu(state),
        },
      ),
    );
  }
}

class _Contenu extends StatefulWidget {
  const _Contenu(this.state);

  final TraverseesPret state;

  @override
  State<_Contenu> createState() => _ContenuState();
}

class _ContenuState extends State<_Contenu> {
  final _eclat = TextEditingController();
  int? _passeurId;
  int? _routeId;
  String _filtre = 'Tout';

  @override
  void dispose() {
    _eclat.dispose();
    super.dispose();
  }

  Future<void> _juger() async {
    final cubit = context.read<TraverseesCubit>();
    final passeurId = _passeurId;
    final routeId = _routeId;
    if (passeurId == null || routeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(Lexique.choisirPasseurEtRoute)),
      );
      return;
    }
    // Un champ vide ou illisible vaut 0 : la règle du domaine le refuse.
    await cubit.juger(
      passeurId: passeurId,
      routeId: routeId,
      eclat: int.tryParse(_eclat.text) ?? 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final pseudonymes = {for (final p in state.passeurs) p.id: p.pseudonyme};
    final dernier = state.dernier;
    final passeurValide = state.passeurs.any((p) => p.id == _passeurId);
    final routeValide = state.routes.any((r) => r.id == _routeId);
    final stats = statistiques(state.traversees);
    final traversees = state.traversees
        .where(
          (t) =>
              _filtre == 'Tout' || (t.issue.estTenue == (_filtre == 'Tenus')),
        )
        .toList();
    final formulaire = CarteLunaire(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('La traversée', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          KeyedSubtree(
            key: ValueKey(
              'passeurs:${state.passeurs.map((p) => p.id).join(',')}',
            ),
            child: DropdownButtonFormField<int>(
              key: const Key('champ_passeur'),
              initialValue: passeurValide ? _passeurId : null,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: Lexique.passeurAJuger,
              ),
              items: [
                for (final passeur in state.passeurs)
                  DropdownMenuItem(
                    value: passeur.id,
                    child: Text(passeur.pseudonyme),
                  ),
              ],
              onChanged: (id) => _passeurId = id,
            ),
          ),
          const SizedBox(height: 16),
          KeyedSubtree(
            key: ValueKey('routes:${state.routes.map((r) => r.id).join(',')}'),
            child: DropdownButtonFormField<int>(
              key: const Key('champ_route'),
              initialValue: routeValide ? _routeId : null,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: Lexique.routeATraverser,
              ),
              items: [
                for (final route in state.routes)
                  DropdownMenuItem(
                    value: route.id,
                    child: Text(Lexique.choixDeRoute(route)),
                  ),
              ],
              onChanged: (id) => _routeId = id,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('champ_eclat'),
            controller: _eclat,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9-]')),
            ],
            decoration: const InputDecoration(labelText: Lexique.eclatDeLaLune),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final eclat in [1, 5, 10, 15, 20])
                ActionChip(
                  key: Key('eclat_rapide_$eclat'),
                  label: Text('$eclat'),
                  onPressed: () => _eclat.text = '$eclat',
                ),
            ],
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: _juger,
              child: const Text(Lexique.jugerLaTraversee),
            ),
          ),
        ],
      ),
    );
    final journal = CarteLunaire(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (dernier != null) ...[
            Container(
              key: Key(
                dernier.issue.estTenue ? 'verdict_tenu' : 'verdict_rompu',
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    (dernier.issue.estTenue
                            ? ThemeLunaire.sarcelle
                            : ThemeLunaire.cramoisi)
                        .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Lexique.dernierJugement(dernier),
                    key: const Key('dernier_jugement'),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(Lexique.detailJugement(dernier)),
                  if (Lexique.nouveauRang(dernier) case final annonce?)
                    Text(annonce),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            Lexique.historique,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Wrap(
            spacing: 24,
            children: [
              _statistique('Jugements', '${stats.jugements}', 'stat_jugements'),
              _statistique('Passages tenus', '${stats.tenus}', 'stat_tenus'),
              _statistique(
                'Réussite',
                '${stats.tauxDeReussite} %',
                'stat_reussite',
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final filtre in ['Tout', 'Tenus', 'Rompus'])
                ChoiceChip(
                  label: Text(filtre),
                  selected: _filtre == filtre,
                  onSelected: (_) => setState(() => _filtre = filtre),
                ),
            ],
          ),
          if (state.traversees.isEmpty)
            const Text(Lexique.aucuneTraversee)
          else if (traversees.isEmpty)
            const Text('Aucune traversée pour ce filtre.')
          else
            SizedBox(
              height: math.min(360.0, traversees.length * 72.0),
              child: ListView.builder(
                itemCount: traversees.length,
                itemBuilder: (context, index) {
                  final traversee = traversees[index];
                  return ListTile(
                    title: Text(
                      '${pseudonymes[traversee.passeurId] ?? '?'} · '
                      'Route n° ${traversee.routeId}',
                    ),
                    subtitle: Text(Lexique.resumeTraversee(traversee)),
                  );
                },
              ),
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, contraintes) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1220),
            child: contraintes.maxWidth >= 700
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: formulaire),
                      const SizedBox(width: 16),
                      Expanded(child: journal),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [formulaire, const SizedBox(height: 16), journal],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _statistique(String titre, String valeur, String cle) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        valeur,
        key: Key(cle),
        style: const TextStyle(
          color: ThemeLunaire.orLunaire,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(titre, style: const TextStyle(color: ThemeLunaire.texteAttenue)),
    ],
  );
}
