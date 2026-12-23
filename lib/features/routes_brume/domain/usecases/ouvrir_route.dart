// Cas d'usage : ouvrir une route. Réservé au greffier.
import '../../../../core/domain/erreur_metier.dart';
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/nature_peril.dart';
import '../entities/route_brume.dart';
import '../repositories/routes_repository.dart';

class OuvrirRoute {
  OuvrirRoute(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final RoutesRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Ouvre la route, ou lève [AccesRefuse] si le rôle courant n'est pas autorisé.
  Future<RouteBrume> call({
    required NaturePeril nature,
    required int peril,
    required int usure,
    required int renomPromis,
  }) async {
    garde.verifier(_utilisateur);
    if (peril < 1) {
      throw const ErreurMetier(
        code: 'peril_invalide',
        message: 'Le péril d’une route doit être d’au moins 1.',
      );
    }
    if (usure < 0) {
      throw const ErreurMetier(
        code: 'usure_invalide',
        message: 'L’usure d’une route ne peut pas être négative.',
      );
    }
    if (renomPromis < 0) {
      throw const ErreurMetier(
        code: 'renom_promis_invalide',
        message: 'Le renom promis ne peut pas être négatif.',
      );
    }
    return _repository.ajouter(
      RouteBrume(
        nature: nature,
        peril: peril,
        usure: usure,
        renomPromis: renomPromis,
      ),
    );
  }
}
