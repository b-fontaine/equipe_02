// Cubit de l'historique d'un passeur : charge ses traversées.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/usecases/lire_historique_passeur.dart';
import 'historique_passeur_state.dart';

class HistoriquePasseurCubit extends Cubit<HistoriquePasseurState> {
  HistoriquePasseurCubit({
    required this.passeurId,
    required this._lireHistoriquePasseur,
  }) : super(const HistoriqueChargement());

  final int passeurId;
  final LireHistoriquePasseur _lireHistoriquePasseur;

  Future<void> charger() async {
    emit(const HistoriqueChargement());
    try {
      emit(HistoriquePret(await _lireHistoriquePasseur(passeurId)));
    } on Exception catch (e) {
      emit(HistoriqueErreur('Lecture de l’historique impossible : $e'));
    }
  }
}
