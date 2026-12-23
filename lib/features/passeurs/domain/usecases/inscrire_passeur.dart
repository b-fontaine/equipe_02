// Cas d'usage : inscrire un passeur au rang 1, avec le souffle de départ de sa voie. Réservé au greffier.
import '../../../../core/domain/erreur_metier.dart';
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';
import '../entities/voie.dart';
import '../regles/pseudonyme.dart';
import '../repositories/passeurs_repository.dart';

class InscrirePasseur {
  InscrirePasseur(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Inscrit le passeur, ou lève [AccesRefuse] si le rôle courant n'est pas autorisé.
  Future<Passeur> call({
    required String pseudonyme,
    required Voie voie,
    String? proprietaireId,
  }) async {
    garde.verifier(_utilisateur);
    final propre = normaliserPseudonyme(pseudonyme);
    if (await _repository.existePseudonyme(propre)) {
      throw const ErreurMetier(
        code: 'pseudonyme_deja_pris',
        message: 'Ce pseudonyme est déjà pris.',
      );
    }
    return _repository.ajouter(
      Passeur(
        pseudonyme: propre,
        voie: voie,
        rang: 1,
        renom: 0,
        souffleActuel: voie.souffleRang1,
        proprietaireId: proprietaireId,
      ),
    );
  }
}
