// Garde d'accès : autorise une action seulement pour certains rôles.
import 'role.dart';
import 'utilisateur_courant.dart';

/// Erreur levée quand le rôle courant n'est pas autorisé.
class AccesRefuse implements Exception {
  const AccesRefuse(
    this.role,
    this.rolesAutorises, {
    this.proprietairePossible = false,
  });

  final Role role;
  final Set<Role> rolesAutorises;

  /// Vrai quand le propriétaire de la ressource aurait aussi été autorisé.
  final bool proprietairePossible;

  @override
  String toString() =>
      'Accès refusé : action réservée au rôle '
      '${rolesAutorises.map((r) => r.name).join(' ou ')}'
      '${proprietairePossible ? ' ou au propriétaire' : ''}.';
}

class RequireRole {
  const RequireRole(this.rolesAutorises);

  final Set<Role> rolesAutorises;

  /// Vrai si [utilisateur] a l'un des rôles autorisés.
  bool autorise(UtilisateurCourant utilisateur) =>
      rolesAutorises.contains(utilisateur.role);

  /// Ne fait rien si l'accès est autorisé, lève [AccesRefuse] sinon.
  void verifier(UtilisateurCourant utilisateur) {
    if (!autorise(utilisateur)) {
      throw AccesRefuse(utilisateur.role, rolesAutorises);
    }
  }

  /// Comme [verifier], mais accepte aussi l'utilisateur dont l'identifiant est [proprietaireId].
  void verifierOuProprietaire(
    UtilisateurCourant utilisateur, {
    required String? proprietaireId,
  }) {
    if (autorise(utilisateur)) return;
    if (proprietaireId != null && proprietaireId == utilisateur.identifiant) {
      return;
    }
    throw AccesRefuse(
      utilisateur.role,
      rolesAutorises,
      proprietairePossible: true,
    );
  }
}
