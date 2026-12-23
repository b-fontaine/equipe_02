// Cubit de l'écran des traversées : charge les choix, juge une traversée, produit les états.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/erreur_metier.dart';
import '../../../core/domain/roles/require_role.dart';
import '../../../core/presentation/lexique.dart';
import '../../passeurs/domain/usecases/lire_passeurs.dart';
import '../../routes_brume/domain/usecases/lire_routes.dart';
import '../domain/entities/traversee.dart';
import '../domain/usecases/juger_une_traversee.dart';
import '../domain/usecases/lire_traversees.dart';
import 'traversees_state.dart';

class TraverseesCubit extends Cubit<TraverseesState> {
  TraverseesCubit({
    required this._lirePasseurs,
    required this._lireRoutes,
    required this._lireTraversees,
    required this._jugerUneTraversee,
  }) : super(const TraverseesChargement());

  final LirePasseurs _lirePasseurs;
  final LireRoutes _lireRoutes;
  final LireTraversees _lireTraversees;
  final JugerUneTraversee _jugerUneTraversee;

  Future<void> charger() async {
    emit(const TraverseesChargement());
    try {
      emit(await _etat());
    } on Exception catch (e) {
      emit(TraverseesErreur('Lecture des traversées impossible : $e'));
    }
  }

  Future<void> juger({
    required int passeurId,
    required int routeId,
    required int eclat,
  }) async {
    try {
      final traversee = await _jugerUneTraversee(
        passeurId: passeurId,
        routeId: routeId,
        eclat: eclat,
      );
      emit(await _etat(dernier: traversee));
    } on AccesRefuse catch (refus) {
      await _alerter(Lexique.accesRefuse(refus));
    } on ErreurMetier catch (refus) {
      await _alerter(refus.message);
    } on Exception catch (e) {
      emit(TraverseesErreur('Jugement impossible : $e'));
    }
  }

  Future<TraverseesPret> _etat({Traversee? dernier, String? alerte}) async =>
      TraverseesPret(
        passeurs: await _lirePasseurs(),
        routes: await _lireRoutes(),
        traversees: await _lireTraversees(),
        dernier: dernier,
        alerte: alerte,
      );

  Future<void> _alerter(String message) async {
    // Un état égal au précédent est ignoré : on efface d'abord l'alerte
    // pour qu'un second refus identique l'affiche de nouveau.
    emit(await _etat());
    emit(await _etat(alerte: message));
  }
}
