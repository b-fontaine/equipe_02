// Cas d'usage : changer le pseudonyme d'un passeur. Le reste de la fiche est régi par les règles de jugement.
// Réservé au greffier, ou au passeur propriétaire de la fiche.
import '../../../../core/domain/erreur_metier.dart';
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';
import '../regles/pseudonyme.dart';
import '../repositories/passeurs_repository.dart';
import 'lire_passeur.dart';

class ModifierPasseur {
  ModifierPasseur(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Modifie la fiche, ou lève [AccesRefuse] si l'utilisateur n'y a pas droit.
  Future<Passeur> call({required int id, required String pseudonyme}) async {
    final passeur = await _repository.lire(id) ?? (throw passeurIntrouvable);
    garde.verifierOuProprietaire(
      _utilisateur,
      proprietaireId: passeur.proprietaireId,
    );
    final propre = normaliserPseudonyme(pseudonyme);
    if (propre != passeur.pseudonyme &&
        await _repository.existePseudonyme(propre)) {
      throw const ErreurMetier(
        code: 'pseudonyme_deja_pris',
        message: 'Ce pseudonyme est déjà pris.',
      );
    }
    final modifie = passeur.copyWith(pseudonyme: propre);
    await _repository.mettreAJour(modifie);
    return modifie;
  }
}
