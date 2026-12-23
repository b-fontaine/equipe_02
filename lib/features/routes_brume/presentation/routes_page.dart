// Écran des routes : liste des routes ouvertes et formulaire d'ouverture d'une route.
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/lexique.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import '../../../core/presentation/theme/composants_lunaires.dart';
import '../domain/entities/nature_peril.dart';
import 'routes_cubit.dart';
import 'routes_state.dart';

class RoutesPage extends StatelessWidget {
  const RoutesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const InsigneLune(),
        title: const Text(Lexique.titreRoutes),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Les onglets cohabitent dans la même page : chaque bouton a son étiquette de transition.
        heroTag: 'ouvrir_une_route',
        onPressed: () => _ouvrir(context),
        icon: const Icon(Icons.add),
        label: const Text(Lexique.ouvrirUneRoute),
      ),
      body: BlocConsumer<RoutesCubit, RoutesState>(
        listenWhen: (avant, apres) =>
            apres is RoutesPret && apres.alerte != null,
        listener: (context, state) {
          if (state case RoutesPret(alerte: final message?)) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) => switch (state) {
          RoutesChargement() => const Center(
            child: CircularProgressIndicator(),
          ),
          RoutesErreur(:final message) => Center(child: Text(message)),
          RoutesPret(:final routes) =>
            routes.isEmpty
                ? const Center(child: Text(Lexique.aucuneRoute))
                : ListView(
                    padding: const .only(bottom: 88),
                    children: [
                      for (final route in routes)
                        Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: const Icon(Icons.route_outlined),
                            title: Text('Route n° ${route.id}'),
                            subtitle: Text(Lexique.resumeRoute(route)),
                          ),
                        ),
                    ],
                  ),
        },
      ),
    );
  }

  Future<void> _ouvrir(BuildContext context) async {
    final cubit = context.read<RoutesCubit>();
    final saisie =
        await showDialog<
          ({NaturePeril nature, int peril, int usure, int renomPromis})
        >(context: context, builder: (_) => const _FormulaireRoute());
    if (saisie != null) {
      await cubit.ouvrir(
        nature: saisie.nature,
        peril: saisie.peril,
        usure: saisie.usure,
        renomPromis: saisie.renomPromis,
      );
    }
  }
}

class _FormulaireRoute extends StatefulWidget {
  const _FormulaireRoute();

  @override
  State<_FormulaireRoute> createState() => _FormulaireRouteState();
}

class _FormulaireRouteState extends State<_FormulaireRoute> {
  final _peril = TextEditingController();
  final _usure = TextEditingController(text: '0');
  final _renomPromis = TextEditingController(text: '0');
  NaturePeril _nature = NaturePeril.bete;

  @override
  void dispose() {
    _peril.dispose();
    _usure.dispose();
    _renomPromis.dispose();
    super.dispose();
  }

  Widget _champNombre(
    Key cle,
    TextEditingController controleur,
    String libelle,
  ) => TextField(
    key: cle,
    controller: controleur,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9-]'))],
    decoration: InputDecoration(labelText: libelle),
  );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(Lexique.nouvelleRoute),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: .min,
          children: [
            DropdownButtonFormField<NaturePeril>(
              key: const Key('champ_nature'),
              initialValue: _nature,
              decoration: const InputDecoration(
                labelText: Lexique.natureDuPeril,
              ),
              items: [
                for (final nature in NaturePeril.values)
                  DropdownMenuItem(
                    value: nature,
                    child: Text(Lexique.nature(nature)),
                  ),
              ],
              onChanged: (nature) =>
                  setState(() => _nature = nature ?? _nature),
            ),
            const SizedBox(height: 16),
            _champNombre(const Key('champ_peril'), _peril, Lexique.peril),
            const SizedBox(height: 16),
            _champNombre(const Key('champ_usure'), _usure, Lexique.usure),
            const SizedBox(height: 16),
            _champNombre(
              const Key('champ_renom_promis'),
              _renomPromis,
              Lexique.renomPromis,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(Lexique.annuler),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            nature: _nature,
            // Un champ vide ou illisible vaut 0 : la règle du domaine le refuse pour le péril.
            peril: int.tryParse(_peril.text) ?? 0,
            usure: int.tryParse(_usure.text) ?? 0,
            renomPromis: int.tryParse(_renomPromis.text) ?? 0,
          )),
          child: const Text(Lexique.ouvrir),
        ),
      ],
    );
  }
}
