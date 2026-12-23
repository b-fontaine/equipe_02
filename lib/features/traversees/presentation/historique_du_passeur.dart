// Historique des traversées d'un passeur, affiché sur sa fiche.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection.dart';
import '../../../core/presentation/lexique.dart';
import 'historique_passeur_cubit.dart';
import 'historique_passeur_state.dart';

class HistoriqueDuPasseur extends StatelessWidget {
  const HistoriqueDuPasseur({super.key, required this.passeurId});

  final int passeurId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HistoriquePasseurCubit>(param1: passeurId)..charger(),
      child: BlocBuilder<HistoriquePasseurCubit, HistoriquePasseurState>(
        builder: (context, state) => Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              Lexique.historiqueDesTraversees,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            switch (state) {
              HistoriqueChargement() => const LinearProgressIndicator(),
              HistoriqueErreur(:final message) => Text(message),
              HistoriquePret(:final traversees) =>
                traversees.isEmpty
                    ? const Text(Lexique.aucuneTraverseePourCePasseur)
                    : Column(
                        children: [
                          for (final traversee in traversees)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                '${Lexique.numeroDeRoute(traversee.routeId)} · '
                                '${Lexique.issue(traversee.issue)}',
                              ),
                              subtitle: Text(
                                Lexique.detailHistorique(traversee),
                              ),
                            ),
                        ],
                      ),
            },
          ],
        ),
      ),
    );
  }
}
