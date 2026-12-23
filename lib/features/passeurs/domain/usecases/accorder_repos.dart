// Cas d'usage : accorder un repos à un passeur épuisé, qui retrouve le souffle maximum de son rang.
// Réservé au greffier.
import '../../../../core/domain/erreur_metier.dart';
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';
import '../repositories/passeurs_repository.dart';
import 'lire_passeur.dart';

class AccorderRepos {
  AccorderRepos(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Accorde le repos, ou lève [AccesRefuse] si le rôle courant n'est pas autorisé.
  Future<Passeur> call(int id) async {
    garde.verifier(_utilisateur);
    final passeur = await _repository.lire(id) ?? (throw passeurIntrouvable);
    if (passeur.souffleActuel > 0) {
      throw const ErreurMetier(
        code: 'passeur_non_epuise',
        message: 'Seul un passeur épuisé (0 souffle) peut se reposer.',
      );
    }
    final repose = passeur.copyWith(
      souffleActuel: passeur.voie.souffleMaximum(passeur.rang),
    );
    await _repository.mettreAJour(repose);
    return repose;
  }
}
