// Cubit de la fiche d'un passeur : lire, renommer, supprimer, accorder un repos.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/erreur_metier.dart';
import '../../../core/domain/roles/require_role.dart';
import '../../../core/presentation/lexique.dart';
import '../domain/entities/passeur.dart';
import '../domain/usecases/accorder_repos.dart';
import '../domain/usecases/lire_passeur.dart';
import '../domain/usecases/modifier_passeur.dart';
import '../domain/usecases/supprimer_passeur.dart';
import 'fiche_passeur_state.dart';

class FichePasseurCubit extends Cubit<FichePasseurState> {
  FichePasseurCubit({
    required this.passeurId,
    required this._lirePasseur,
    required this._modifierPasseur,
    required this._supprimerPasseur,
    required this._accorderRepos,
  }) : super(const FicheChargement());

  final int passeurId;
  final LirePasseur _lirePasseur;
  final ModifierPasseur _modifierPasseur;
  final SupprimerPasseur _supprimerPasseur;
  final AccorderRepos _accorderRepos;

  Future<void> accorderRepos() async {
    try {
      emit(FichePrete(passeur: await _accorderRepos(passeurId)));
    } on AccesRefuse catch (refus) {
      await _alerter(Lexique.accesRefuse(refus));
    } on ErreurMetier catch (refus) {
      await _alerter(refus.message);
    } on Exception catch (e) {
      emit(FicheErreur('Repos impossible : $e'));
    }
  }

  Future<void> charger() async {
    emit(const FicheChargement());
    try {
      emit(FichePrete(passeur: await _lirePasseur(passeurId)));
    } on ErreurMetier catch (refus) {
      emit(FicheErreur(refus.message));
    } on Exception catch (e) {
      emit(FicheErreur('Lecture de la fiche impossible : $e'));
    }
  }

  Future<void> renommer(String pseudonyme) async {
    try {
      final modifie = await _modifierPasseur(
        id: passeurId,
        pseudonyme: pseudonyme,
      );
      emit(FichePrete(passeur: modifie));
    } on AccesRefuse catch (refus) {
      await _alerter(Lexique.accesRefuse(refus));
    } on ErreurMetier catch (refus) {
      await _alerter(refus.message);
    } on Exception catch (e) {
      emit(FicheErreur('Modification impossible : $e'));
    }
  }

  Future<void> supprimer() async {
    try {
      await _supprimerPasseur(passeurId);
      emit(const FicheSupprimee());
    } on AccesRefuse catch (refus) {
      await _alerter(Lexique.accesRefuse(refus));
    } on ErreurMetier catch (refus) {
      await _alerter(refus.message);
    } on Exception catch (e) {
      emit(FicheErreur('Suppression impossible : $e'));
    }
  }

  Future<void> _alerter(String message) async {
    final Passeur passeur;
    try {
      passeur = await _lirePasseur(passeurId);
    } on ErreurMetier catch (absent) {
      emit(FicheErreur(absent.message));
      return;
    }
    // Un état égal au précédent est ignoré : on efface d'abord l'alerte
    // pour qu'un second refus identique l'affiche de nouveau.
    emit(FichePrete(passeur: passeur));
    emit(FichePrete(passeur: passeur, alerte: message));
  }
}
