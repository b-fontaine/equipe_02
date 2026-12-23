// Cubit de l'écran du registre : reçoit les actions du greffier et produit les états.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/erreur_metier.dart';
import '../../../core/domain/roles/require_role.dart';
import '../../../core/presentation/lexique.dart';
import '../domain/entities/voie.dart';
import '../domain/usecases/inscrire_passeur.dart';
import '../domain/usecases/lire_passeurs.dart';
import 'passeurs_state.dart';

class PasseursCubit extends Cubit<PasseursState> {
  PasseursCubit({required this._lirePasseurs, required this._inscrirePasseur})
    : super(const PasseursChargement());

  final LirePasseurs _lirePasseurs;
  final InscrirePasseur _inscrirePasseur;

  Future<void> charger() async {
    emit(const PasseursChargement());
    try {
      emit(PasseursPret(passeurs: await _lirePasseurs()));
    } on Exception catch (e) {
      emit(PasseursErreur('Lecture du registre impossible : $e'));
    }
  }

  Future<void> inscrire({
    required String pseudonyme,
    required Voie voie,
    String? proprietaireId,
  }) async {
    try {
      await _inscrirePasseur(
        pseudonyme: pseudonyme,
        voie: voie,
        proprietaireId: proprietaireId,
      );
      emit(PasseursPret(passeurs: await _lirePasseurs()));
    } on AccesRefuse catch (refus) {
      await _alerter(Lexique.accesRefuse(refus));
    } on ErreurMetier catch (refus) {
      await _alerter(refus.message);
    } on Exception catch (e) {
      emit(PasseursErreur('Inscription impossible : $e'));
    }
  }

  Future<void> _alerter(String message) async {
    final passeurs = await _lirePasseurs();
    // Un état égal au précédent est ignoré : on efface d'abord l'alerte
    // pour qu'un second refus identique l'affiche de nouveau.
    emit(PasseursPret(passeurs: passeurs));
    emit(PasseursPret(passeurs: passeurs, alerte: message));
  }
}
