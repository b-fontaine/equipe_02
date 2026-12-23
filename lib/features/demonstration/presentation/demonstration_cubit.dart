// Cubit du jeu de démonstration : charge le jeu et dit ce qui s'est passé.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/erreur_metier.dart';
import '../../../core/domain/roles/require_role.dart';
import '../../../core/presentation/lexique.dart';
import '../domain/usecases/charger_jeu_de_demonstration.dart';
import 'demonstration_state.dart';

class DemonstrationCubit extends Cubit<DemonstrationState> {
  DemonstrationCubit({required this._chargerJeuDeDemonstration})
    : super(const DemonstrationAucune());

  final ChargerJeuDeDemonstration _chargerJeuDeDemonstration;

  Future<void> charger() async {
    emit(const DemonstrationEnCours());
    try {
      emit(DemonstrationChargee(await _chargerJeuDeDemonstration()));
    } on AccesRefuse catch (refus) {
      emit(DemonstrationRefusee(Lexique.accesRefuse(refus)));
    } on ErreurMetier catch (refus) {
      emit(DemonstrationRefusee(refus.message));
    } on Exception catch (e) {
      emit(DemonstrationRefusee('Chargement impossible : $e'));
    }
  }
}
