// Cas d'usage : lire une fiche de passeur (ouvert à tous les rôles).
import '../../../../core/domain/erreur_metier.dart';
import '../entities/passeur.dart';
import '../repositories/passeurs_repository.dart';

const passeurIntrouvable = ErreurMetier(
  code: 'passeur_introuvable',
  message: 'Cette fiche n’existe pas (ou plus).',
);

class LirePasseur {
  LirePasseur(this._repository);

  final PasseursRepository _repository;

  Future<Passeur> call(int id) async =>
      await _repository.lire(id) ?? (throw passeurIntrouvable);
}
