// Cubit du bandeau « À surveiller » : charge les passeurs épuisés et ceux qui vont changer de rang.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/usecases/lire_passeurs_a_surveiller.dart';
import 'surveillance_state.dart';

class SurveillanceCubit extends Cubit<SurveillanceState> {
  SurveillanceCubit({required this._lirePasseursASurveiller})
    : super(const SurveillanceChargement());

  final LirePasseursASurveiller _lirePasseursASurveiller;

  Future<void> charger() async {
    emit(const SurveillanceChargement());
    try {
      emit(SurveillancePrete(await _lirePasseursASurveiller()));
    } on Exception catch (e) {
      emit(SurveillanceErreur('Lecture de la surveillance impossible : $e'));
    }
  }
}
