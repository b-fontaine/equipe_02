// Contexte partagé par les étapes des scénarios d'acceptation de la règle de jugement.
// Il applique la règle pure `jugerTraversee` : aucun écran, aucune base.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/jugement.dart';
import 'package:projet_fil_rouge/features/traversees/domain/regles/juger_traversee.dart';

class ContexteJugement {
  Passeur? _passeur;
  RouteBrume? _route;
  Jugement? _jugement;
  ErreurMetier? _refus;

  /// Repart de zéro : appelé par la première étape de chaque scénario.
  void definirPasseur({
    required String voie,
    required int rang,
    required int souffle,
    required int renom,
  }) {
    _route = null;
    _jugement = null;
    _refus = null;
    _passeur = Passeur(
      id: 1,
      pseudonyme: 'Passeur-de-test',
      voie:
          Voie.depuisCode(voie) ??
          (throw ArgumentError('voie inconnue : $voie')),
      rang: rang,
      renom: renom,
      souffleActuel: souffle,
    );
  }

  void definirRoute({
    required String nature,
    required int peril,
    required int usure,
    required int renomPromis,
  }) {
    _route = RouteBrume(
      id: 1,
      nature:
          NaturePeril.depuisCode(nature) ??
          (throw ArgumentError('nature inconnue : $nature')),
      peril: peril,
      usure: usure,
      renomPromis: renomPromis,
    );
  }

  void juger(int eclat) {
    try {
      _jugement = jugerTraversee(
        passeur: _passeur!,
        route: _route!,
        eclat: eclat,
      );
    } on ErreurMetier catch (refus) {
      _refus = refus;
    }
  }

  /// Le jugement rendu ; échoue si la règle a refusé de juger.
  Jugement get jugement {
    expect(
      _refus,
      isNull,
      reason: 'le jugement a été refusé : ${_refus?.code}',
    );
    return _jugement!;
  }

  ErreurMetier? get refus => _refus;
}

final contexteJugement = ContexteJugement();
