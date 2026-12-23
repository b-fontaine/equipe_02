// Cas d'usage : charger le jeu de démonstration en jouant son plan avec les vraies règles du jugement.
// Réservé au greffier, et seulement sur un registre vide.
import 'package:equatable/equatable.dart';

import '../../../../core/domain/erreur_metier.dart';
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../../../passeurs/domain/entities/passeur.dart';
import '../../../passeurs/domain/repositories/passeurs_repository.dart';
import '../../../routes_brume/domain/repositories/routes_repository.dart';
import '../../../traversees/domain/entities/traversee.dart';
import '../../../traversees/domain/regles/juger_traversee.dart';
import '../../../traversees/domain/repositories/traversees_repository.dart';
import '../services/source_de_demonstration.dart';

/// Ce que le chargement a créé.
class ResumeDemonstration extends Equatable {
  const ResumeDemonstration({
    required this.passeurs,
    required this.routes,
    required this.traversees,
  });

  final int passeurs;
  final int routes;
  final int traversees;

  @override
  List<Object?> get props => [passeurs, routes, traversees];
}

class ChargerJeuDeDemonstration {
  ChargerJeuDeDemonstration({
    required this._passeurs,
    required this._routes,
    required this._traversees,
    required this._utilisateur,
    required this._source,
  });

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _passeurs;
  final RoutesRepository _routes;
  final TraverseesRepository _traversees;
  final UtilisateurCourant _utilisateur;
  final SourceDeDemonstration _source;

  /// Charge le jeu, ou lève [AccesRefuse] si le rôle courant n'est pas autorisé.
  Future<ResumeDemonstration> call() async {
    garde.verifier(_utilisateur);
    if ((await _passeurs.lireTous()).isNotEmpty ||
        (await _routes.lireToutes()).isNotEmpty) {
      throw const ErreurMetier(
        code: 'registre_non_vide',
        message:
            'Le jeu de démonstration ne se charge que sur un registre vide.',
      );
    }
    final plan = _source.creer();
    final passeurs = <Passeur>[
      for (final demo in plan.passeurs)
        await _passeurs.ajouter(
          Passeur(
            pseudonyme: demo.pseudonyme,
            voie: demo.voie,
            rang: 1,
            renom: 0,
            souffleActuel: demo.voie.souffleRang1,
            proprietaireId: demo.proprietaireId,
          ),
        ),
    ];
    final routes = [
      for (final route in plan.routes) await _routes.ajouter(route),
    ];
    for (final demo in plan.traversees) {
      var passeur = passeurs[demo.indexPasseur];
      if (passeur.souffleActuel == 0) {
        // Le greffier accorde le repos avant de juger de nouveau un passeur épuisé.
        passeur = passeur.copyWith(
          souffleActuel: passeur.voie.souffleMaximum(passeur.rang),
        );
        await _passeurs.mettreAJour(passeur);
      }
      final route = routes[demo.indexRoute];
      final jugement = jugerTraversee(
        passeur: passeur,
        route: route,
        eclat: demo.eclat,
      );
      await _traversees.enregistrerJugement(
        Traversee(
          passeurId: passeur.id!,
          routeId: route.id!,
          eclat: demo.eclat,
          total: jugement.total,
          issue: jugement.issue,
          soufflePerdu: jugement.soufflePerdu,
          renomGagne: jugement.renomGagne,
          rangAvant: passeur.rang,
          rangApres: jugement.passeurApres.rang,
          jugeLe: demo.jugeLe.toUtc(),
        ),
        jugement.passeurApres,
      );
      passeurs[demo.indexPasseur] = jugement.passeurApres;
    }
    return ResumeDemonstration(
      passeurs: passeurs.length,
      routes: routes.length,
      traversees: plan.traversees.length,
    );
  }
}
