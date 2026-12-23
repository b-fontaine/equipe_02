// Écran du registre : liste des passeurs, inscription d'un nouveau passeur, mention d'information.
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/lexique.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import '../domain/entities/voie.dart';
import 'bandeau_surveillance.dart';
import 'fiche_passeur_page.dart';
import 'passeurs_cubit.dart';
import 'passeurs_state.dart';
import 'surveillance_cubit.dart';

class PasseursPage extends StatelessWidget {
  const PasseursPage({super.key});

  @override
  Widget build(BuildContext context) {
    // La surveillance dépend des passeurs : elle se relit à chaque nouvelle liste.
    return BlocListener<PasseursCubit, PasseursState>(
      listenWhen: (avant, apres) => apres is PasseursPret,
      listener: (context, state) =>
          unawaited(context.read<SurveillanceCubit>().charger()),
      child: _page(context),
    );
  }

  Widget _page(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
        Expanded(
          child: state.passeurs.isEmpty
              ? const Center(child: Text(Lexique.aucunPasseur))
              : ListView(
                  children: [
                    for (final passeur in state.passeurs)
                      ListTile(
                        title: Text(passeur.pseudonyme),
                        subtitle: Text(Lexique.resume(passeur)),
                        onTap: () => _ouvrirLaFiche(context, passeur.id!),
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
