// Écran du registre : liste des passeurs, inscription d'un nouveau passeur, mention d'information.
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/lexique.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import '../../../core/presentation/theme/composants_lunaires.dart';
import '../../demonstration/presentation/demonstration_cubit.dart';
import '../../demonstration/presentation/demonstration_state.dart';
import '../../routes_brume/presentation/routes_cubit.dart';
import '../../traversees/presentation/traversees_cubit.dart';
import '../domain/entities/voie.dart';
import '../domain/usecases/importer_passeurs_csv.dart';
import 'bandeau_surveillance.dart';
import 'fiche_passeur_page.dart';
import 'import_csv_cubit.dart';
import 'import_csv_state.dart';
import 'passeurs_cubit.dart';
import 'passeurs_state.dart';
import 'surveillance_cubit.dart';

class PasseursPage extends StatelessWidget {
  const PasseursPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // La surveillance dépend des passeurs : elle se relit à chaque nouvelle liste.
        BlocListener<PasseursCubit, PasseursState>(
          listenWhen: (avant, apres) => apres is PasseursPret,
          listener: (context, state) =>
              unawaited(context.read<SurveillanceCubit>().charger()),
        ),
        BlocListener<DemonstrationCubit, DemonstrationState>(
          listener: _surDemonstration,
        ),
        BlocListener<ImportCsvCubit, ImportCsvState>(listener: _surImport),
      ],
      child: _page(context),
    );
  }

  void _surImport(BuildContext context, ImportCsvState state) {
    switch (state) {
      case ImportTermine(:final rapport):
        unawaited(context.read<PasseursCubit>().charger());
        unawaited(
          showDialog<void>(
            context: context,
            builder: (_) => _RapportDImport(rapport),
          ),
        );
      case ImportRefuse(:final message):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      case ImportAucun() || ImportEnCours():
        break;
    }
  }

  void _surDemonstration(BuildContext context, DemonstrationState state) {
    final messager = ScaffoldMessenger.of(context);
    switch (state) {
      case DemonstrationChargee(:final resume):
        messager.showSnackBar(
          SnackBar(content: Text(Lexique.jeuCharge(resume))),
        );
        // Les quatre écrans relisent la base : le jeu vient de la remplir.
        unawaited(context.read<PasseursCubit>().charger());
        unawaited(context.read<RoutesCubit>().charger());
        unawaited(context.read<TraverseesCubit>().charger());
      case DemonstrationRefusee(:final message):
        messager.showSnackBar(SnackBar(content: Text(message)));
      case DemonstrationAucune() || DemonstrationEnCours():
        break;
    }
  }

  Widget _page(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const InsigneLune(),
        title: const Text(Lexique.titreRegistre),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Les onglets cohabitent dans la même page : chaque bouton a son étiquette de transition.
        heroTag: 'inscrire_un_passeur',
        onPressed: () => _inscrire(context),
        icon: const Icon(Icons.add),
        label: const Text(Lexique.inscrireUnPasseur),
      ),
      body: BlocConsumer<PasseursCubit, PasseursState>(
        // Effet ponctuel : on n'écoute que les états qui portent une alerte.
        listenWhen: (avant, apres) =>
            apres is PasseursPret && apres.alerte != null,
        listener: (context, state) {
          if (state case PasseursPret(alerte: final message?)) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) => switch (state) {
          PasseursChargement() => const Center(
            child: CircularProgressIndicator(),
          ),
          PasseursErreur(:final message) => Center(child: Text(message)),
          PasseursPret() => _Contenu(state),
        },
      ),
    );
  }

  Future<void> _inscrire(BuildContext context) async {
    final cubit = context.read<PasseursCubit>();
    final saisie =
        await showDialog<({String pseudonyme, Voie voie, String proprietaire})>(
          context: context,
          builder: (_) => const _FormulaireInscription(),
        );
    if (saisie != null) {
      final proprietaire = saisie.proprietaire.trim();
      await cubit.inscrire(
        pseudonyme: saisie.pseudonyme,
        voie: saisie.voie,
        proprietaireId: proprietaire.isEmpty ? null : proprietaire,
      );
    }
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu(this.state);

  final PasseursPret state;

  Future<void> _ouvrirLaFiche(BuildContext context, int id) async {
    final cubit = context.read<PasseursCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => FichePasseurPage(passeurId: id)),
    );
    await cubit.charger();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        const BandeauSurveillance(),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const .fromLTRB(16, 8, 16, 0),
            child: OutlinedButton.icon(
              onPressed: context.read<ImportCsvCubit>().importer,
              icon: const Icon(Icons.upload_file),
              label: const Text(Lexique.importerDesPasseursCsv),
            ),
          ),
        ),
        Expanded(
          child: state.passeurs.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: .min,
                    children: [
                      const Text(Lexique.aucunPasseur),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: context.read<DemonstrationCubit>().charger,
                        child: const Text(Lexique.chargerLeJeuDeDemonstration),
                      ),
                    ],
                  ),
                )
              : ListView(
                  children: [
                    for (final passeur in state.passeurs)
                      Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: const InsigneLune(),
                          title: Text(passeur.pseudonyme),
                          subtitle: Text(Lexique.resume(passeur)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _ouvrirLaFiche(context, passeur.id!),
                        ),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const .fromLTRB(16, 8, 16, 88),
          child: Text(
            Lexique.mentionInformation,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _RapportDImport extends StatelessWidget {
  const _RapportDImport(this.rapport);

  final RapportImport rapport;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(Lexique.rapportDImport),
      content: SizedBox(
        width: 480,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(Lexique.resumeImport(rapport)),
            for (final ligne in rapport.rejetees)
              Text(Lexique.ligneRejetee(ligne)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(Lexique.fermer),
        ),
      ],
    );
  }
}

class _FormulaireInscription extends StatefulWidget {
  const _FormulaireInscription();

  @override
  State<_FormulaireInscription> createState() => _FormulaireInscriptionState();
}

class _FormulaireInscriptionState extends State<_FormulaireInscription> {
  final _pseudonyme = TextEditingController();
  final _proprietaire = TextEditingController();
  Voie _voie = Voie.veneur;

  @override
  void dispose() {
    _pseudonyme.dispose();
    _proprietaire.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(Lexique.nouveauPasseur),
      content: Column(
        mainAxisSize: .min,
        children: [
          TextField(
            key: const Key('champ_pseudonyme'),
            controller: _pseudonyme,
            decoration: const InputDecoration(labelText: Lexique.pseudonyme),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<Voie>(
            key: const Key('champ_voie'),
            initialValue: _voie,
            decoration: const InputDecoration(labelText: Lexique.voieDuPasseur),
            items: [
              for (final voie in Voie.values)
                DropdownMenuItem(value: voie, child: Text(Lexique.voie(voie))),
            ],
            onChanged: (voie) => setState(() => _voie = voie ?? _voie),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('champ_proprietaire'),
            controller: _proprietaire,
            decoration: const InputDecoration(
              labelText: Lexique.proprietaireFacultatif,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(Lexique.annuler),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            pseudonyme: _pseudonyme.text,
            voie: _voie,
            proprietaire: _proprietaire.text,
          )),
          child: const Text(Lexique.inscrire),
        ),
      ],
    );
  }
}
