// Écran de la fiche d'un passeur : consultation, modification du pseudonyme, suppression.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection.dart';
import '../../../core/presentation/lexique.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import '../../../core/presentation/theme/composants_lunaires.dart';
import '../../../core/presentation/theme/theme_lunaire.dart';
import '../../traversees/presentation/historique_du_passeur.dart';
import '../domain/entities/passeur.dart';
import '../domain/regles/rang.dart';
import 'fiche_passeur_cubit.dart';
import 'fiche_passeur_state.dart';

class FichePasseurPage extends StatelessWidget {
  const FichePasseurPage({super.key, required this.passeurId});

  final int passeurId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FichePasseurCubit>(param1: passeurId)..charger(),
      child: BlocConsumer<FichePasseurCubit, FichePasseurState>(
        listenWhen: (avant, apres) =>
            apres is FicheSupprimee ||
            (apres is FichePrete && apres.alerte != null),
        listener: (context, state) {
          if (state is FicheSupprimee) {
            Navigator.of(context).pop();
          } else if (state case FichePrete(alerte: final message?)) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: const Text(Lexique.fiche),
            actions: const [
              Padding(
                padding: .symmetric(horizontal: 8),
                child: SelecteurDeRole(),
              ),
            ],
          ),
          body: switch (state) {
            FicheChargement() || FicheSupprimee() => const Center(
              child: CircularProgressIndicator(),
            ),
            FicheErreur(:final message) => Center(child: Text(message)),
            FichePrete(:final passeur) => _Fiche(passeur),
          },
        ),
      ),
    );
  }
}

class _Fiche extends StatelessWidget {
  const _Fiche(this.passeur);

  final Passeur passeur;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FichePasseurCubit>();
    final prochainRang = renomAvantProchainRang(passeur.renom);
    return ListView(
      padding: const .all(16),
      children: [
        CarteLunaire(
          bordureDoree: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const MedaillonLunaire(key: Key('medaillon_passeur')),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FICHE DU PASSEUR',
                        style: TextStyle(
                          color: ThemeLunaire.orLunaire,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text(
                        passeur.pseudonyme,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(Lexique.ficheVoie(passeur.voie)),
                      Text(Lexique.ficheRang(passeur.rang)),
                    ],
                  ),
                  PastilleDeStatut(
                    texte: passeur.souffleActuel == 0
                        ? Lexique.epuise
                        : 'Prêt à partir',
                    ton: passeur.souffleActuel == 0
                        ? TonStatut.danger
                        : TonStatut.ok,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 24,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: 280,
                    child: JaugeLunaire(
                      titre: 'Souffle',
                      sousTitre: Lexique.ficheSouffle(passeur.souffleActuel),
                      valeur:
                          '${passeur.souffleActuel} / ${passeur.souffleMaximum}',
                      progression: passeur.tauxDeSouffle,
                      couleur: passeur.tauxDeSouffle <= 0.25
                          ? ThemeLunaire.cramoisi
                          : ThemeLunaire.sarcelle,
                    ),
                  ),
                  SizedBox(
                    width: 280,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        JaugeLunaire(
                          titre: 'Renom',
                          sousTitre: prochainRang == null
                              ? 'Rang maximal atteint'
                              : 'Prochain rang à ${passeur.renom + prochainRang}',
                          valeur: '${passeur.renom}',
                          progression: progressionVersProchainRang(
                            passeur.renom,
                          ),
                          couleur: ThemeLunaire.orLunaire,
                        ),
                        Text(Lexique.ficheRenom(passeur.renom)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => _renommer(context, cubit),
              child: const Text(Lexique.modifierLePseudonyme),
            ),
            if (passeur.souffleActuel == 0)
              OutlinedButton(
                onPressed: cubit.accorderRepos,
                child: const Text(Lexique.accorderUnRepos),
              ),
            OutlinedButton(
              onPressed: () => _supprimer(context, cubit),
              child: const Text(Lexique.supprimerLaFiche),
            ),
          ],
        ),
        const SizedBox(height: 24),
        HistoriqueDuPasseur(passeurId: passeur.id!),
      ],
    );
  }

  Future<void> _renommer(BuildContext context, FichePasseurCubit cubit) async {
    final pseudonyme = await showDialog<String>(
      context: context,
      builder: (_) => _FormulairePseudonyme(initial: passeur.pseudonyme),
    );
    if (pseudonyme != null) await cubit.renommer(pseudonyme);
  }

  Future<void> _supprimer(BuildContext context, FichePasseurCubit cubit) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(Lexique.supprimerCetteFiche),
        content: const Text(Lexique.avertissementSuppression),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Lexique.annuler),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(Lexique.supprimer),
          ),
        ],
      ),
    );
    if (confirme ?? false) await cubit.supprimer();
  }
}

class _FormulairePseudonyme extends StatefulWidget {
  const _FormulairePseudonyme({required this.initial});

  final String initial;

  @override
  State<_FormulairePseudonyme> createState() => _FormulairePseudonymeState();
}

class _FormulairePseudonymeState extends State<_FormulairePseudonyme> {
  late final _controleur = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(Lexique.modifierLePseudonyme),
      content: TextField(
        key: const Key('champ_nouveau_pseudonyme'),
        controller: _controleur,
        decoration: const InputDecoration(labelText: Lexique.pseudonyme),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(Lexique.annuler),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controleur.text),
          child: const Text(Lexique.enregistrer),
        ),
      ],
    );
  }
}
