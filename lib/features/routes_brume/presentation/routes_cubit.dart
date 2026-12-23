// Cubit de l'écran des routes : reçoit les actions du greffier et produit les états.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/erreur_metier.dart';
import '../../../core/domain/roles/require_role.dart';
import '../../../core/presentation/lexique.dart';
import '../domain/entities/nature_peril.dart';
import '../domain/usecases/lire_routes.dart';
import '../domain/usecases/ouvrir_route.dart';
import 'routes_state.dart';

class RoutesCubit extends Cubit<RoutesState> {
  RoutesCubit({required this._lireRoutes, required this._ouvrirRoute})
    : super(const RoutesChargement());

  final LireRoutes _lireRoutes;
  final OuvrirRoute _ouvrirRoute;

  Future<void> charger() async {
    emit(const RoutesChargement());
    try {
      emit(RoutesPret(routes: await _lireRoutes()));
    } on Exception catch (e) {
      emit(RoutesErreur('Lecture des routes impossible : $e'));
    }
  }

  Future<void> ouvrir({
    required NaturePeril nature,
    required int peril,
    required int usure,
    required int renomPromis,
  }) async {
    try {
      await _ouvrirRoute(
        nature: nature,
        peril: peril,
        usure: usure,
        renomPromis: renomPromis,
      );
      emit(RoutesPret(routes: await _lireRoutes()));
    } on AccesRefuse catch (refus) {
      await _alerter(Lexique.accesRefuse(refus));
    } on ErreurMetier catch (refus) {
      await _alerter(refus.message);
    } on Exception catch (e) {
      emit(RoutesErreur('Ouverture impossible : $e'));
    }
  }

  Future<void> _alerter(String message) async {
    final routes = await _lireRoutes();
    // Un état égal au précédent est ignoré : on efface d'abord l'alerte
    // pour qu'un second refus identique l'affiche de nouveau.
    emit(RoutesPret(routes: routes));
    emit(RoutesPret(routes: routes, alerte: message));
  }
}
