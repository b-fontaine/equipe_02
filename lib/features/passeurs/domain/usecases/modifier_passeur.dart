// Cas d'usage : changer le pseudonyme d'un passeur. Le reste de la fiche est régi par les règles de jugement.
import '../../../../core/domain/erreur_metier.dart';
import '../entities/passeur.dart';
import '../regles/pseudonyme.dart';
import '../repositories/passeurs_repository.dart';
import 'lire_passeur.dart';

class ModifierPasseur {
  ModifierPasseur(this._repository);

  final PasseursRepository _repository;

  Future<Passeur> call({required int id, required String pseudonyme}) async {
    final passeur = await _repository.lire(id) ?? (throw passeurIntrouvable);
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
