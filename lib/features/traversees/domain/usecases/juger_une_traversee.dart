// Cas d'usage : juger une traversée. Réservé au greffier.
import '../../../../core/domain/erreur_metier.dart';
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../../../../core/domain/services/horloge.dart';
import '../../../passeurs/domain/repositories/passeurs_repository.dart';
import '../../../passeurs/domain/usecases/lire_passeur.dart';
import '../../../routes_brume/domain/repositories/routes_repository.dart';
import '../entities/traversee.dart';
import '../regles/juger_traversee.dart';
import '../repositories/traversees_repository.dart';

class JugerUneTraversee {
  JugerUneTraversee({
    required this._passeurs,
    required this._routes,
    required this._traversees,
    required this._utilisateur,
    required this._horloge,
  });

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _passeurs;
  final RoutesRepository _routes;
  final TraverseesRepository _traversees;
  final UtilisateurCourant _utilisateur;
  final Horloge _horloge;

  /// Juge, enregistre et renvoie la traversée, ou lève [AccesRefuse] si le rôle courant n'est pas autorisé.
  Future<Traversee> call({
    required int passeurId,
    required int routeId,
    required int eclat,
  }) async {
    garde.verifier(_utilisateur);
    final passeur =
        await _passeurs.lire(passeurId) ?? (throw passeurIntrouvable);
    final route =
        await _routes.lire(routeId) ??
        (throw const ErreurMetier(
          code: 'route_introuvable',
          message: 'Cette route n’existe pas (ou plus).',
        ));
    final jugement = jugerTraversee(
      passeur: passeur,
      route: route,
      eclat: eclat,
    );
    return _traversees.enregistrerJugement(
      Traversee(
        passeurId: passeurId,
        routeId: routeId,
        eclat: eclat,
        total: jugement.total,
        issue: jugement.issue,
        soufflePerdu: jugement.soufflePerdu,
        renomGagne: jugement.renomGagne,
        rangAvant: passeur.rang,
        rangApres: jugement.passeurApres.rang,
        jugeLe: _horloge.maintenant().toUtc(),
      ),
      jugement.passeurApres,
    );
  }
}
