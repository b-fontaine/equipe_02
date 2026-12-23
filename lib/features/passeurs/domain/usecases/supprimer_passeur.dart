// Cas d'usage : supprimer la fiche d'un passeur (droit à l'effacement, voir docs/effacement.md).
// Réservé au greffier : un passeur demande l'effacement de sa fiche au greffe.
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../repositories/passeurs_repository.dart';
import 'lire_passeur.dart';

class SupprimerPasseur {
  SupprimerPasseur(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Supprime la fiche, ou lève [AccesRefuse] si le rôle courant n'est pas autorisé.
  Future<void> call(int id) async {
    garde.verifier(_utilisateur);
    if (await _repository.lire(id) == null) throw passeurIntrouvable;
    await _repository.supprimer(id);
  }
}
