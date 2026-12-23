// Écran des traversées : juger une traversée (passeur, route, éclat de la lune) et lire l'historique.
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/lexique.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import 'traversees_cubit.dart';
import 'traversees_state.dart';

class TraverseesPage extends StatelessWidget {
  const TraverseesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
    return ListView(
      padding: const .all(16),
      children: [
        KeyedSubtree(
          key: ValueKey(state.passeurs.map((p) => p.id).join(',')),
          child: DropdownButtonFormField<int>(
            key: const Key('champ_passeur'),
            initialValue: passeurValide ? _passeurId : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: Lexique.passeurAJuger),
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
          key: ValueKey(state.routes.map((r) => r.id).join(',')),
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
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            onPressed: _juger,
            child: const Text(Lexique.jugerLaTraversee),
          ),
        ),
        const SizedBox(height: 16),
        if (dernier != null) ...[
          Text(
            Lexique.dernierJugement(dernier),
            key: const Key('dernier_jugement'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(Lexique.detailJugement(dernier)),
          if (Lexique.nouveauRang(dernier) case final annonce?) Text(annonce),
        ],
        const SizedBox(height: 16),
        Text(
          Lexique.historique,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (state.traversees.isEmpty)
          const Text(Lexique.aucuneTraversee)
        else
          for (final traversee in state.traversees)
            ListTile(
              title: Text(
                '${pseudonymes[traversee.passeurId] ?? '?'} · '
                'Route n° ${traversee.routeId}',
              ),
              subtitle: Text(Lexique.resumeTraversee(traversee)),
            ),
      ],
    );
  }
}
