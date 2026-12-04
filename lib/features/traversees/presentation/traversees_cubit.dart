// Cubit de l'écran des traversées : reçoit uniquement des cas d'usage.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/nature_peril.dart';
import '../domain/entities/passeur.dart';
import '../domain/entities/route_brume.dart';
import '../domain/entities/traversee.dart';
import '../domain/entities/voie.dart';
import '../domain/usecases/juger_une_traversee.dart';
import '../domain/usecases/lire_traversees.dart';
import 'donnees_demo.dart';
import 'traversees_state.dart';

class TraverseesCubit extends Cubit<TraverseesState> {
  TraverseesCubit({
    required this._jugerUneTraversee,
    required this._lireTraversees,
  }) : super(const TraverseesChargement());

  final JugerUneTraversee _jugerUneTraversee;
  final LireTraversees _lireTraversees;
  List<Passeur> _passeurs = List.of(passeursDemo);

  Future<void> charger() async {
    emit(const TraverseesChargement());
    try {
      emit(
        TraverseesPret(
          historique: await _lireTraversees(),
          passeurs: List.unmodifiable(_passeurs),
        ),
      );
    } on Exception catch (e) {
      emit(TraverseesErreur('Lecture du registre impossible : $e'));
    }
  }

  Future<Traversee?> jugerPour({
    required Passeur passeur,
    required RouteBrume route,
    required int eclat,
  }) async {
    try {
      final traversee = await _jugerUneTraversee(
        passeur: passeur,
        route: route,
        eclat: eclat,
      );
      _passeurs = [
        for (final p in _passeurs)
          if (p.nom == passeur.nom) traversee.passeurApres else p,
      ];
      emit(
        TraverseesPret(
          historique: await _lireTraversees(),
          passeurs: List.unmodifiable(_passeurs),
          derniereTraversee: traversee,
        ),
      );
      return traversee;
    } on Exception catch (e) {
      emit(TraverseesErreur('Jugement impossible : $e'));
      return null;
    }
  }

  void accorderRepos(Passeur passeur) {
    _passeurs = [
      for (final p in _passeurs)
        if (p.nom == passeur.nom)
          p.copyWith(souffleActuel: p.souffleMaximum)
        else
          p,
    ];
    final actuel = state;
    emit(
      TraverseesPret(
        historique: actuel is TraverseesPret ? actuel.historique : const [],
        passeurs: List.unmodifiable(_passeurs),
        derniereTraversee: actuel is TraverseesPret
            ? actuel.derniereTraversee
            : null,
      ),
    );
  }

  Future<void> juger({
    required Voie voie,
    int rang = 1,
    required NaturePeril nature,
    required int peril,
    required int eclat,
  }) async {
    final passeur = Passeur(
      nom: 'Passeur de démonstration',
      voie: voie,
      rang: rang,
      renom: 0,
      souffleActuel: voie.souffleMaximum(rang),
      proprietaire: 'pseudo-demo-1',
    );
    final route = RouteBrume(
      titre: 'Route de brume (${nature.name})',
      nature: nature,
      peril: peril,
      usure: 6,
      renomPromis: 100,
    );
    await jugerPour(passeur: passeur, route: route, eclat: eclat);
  }
}
