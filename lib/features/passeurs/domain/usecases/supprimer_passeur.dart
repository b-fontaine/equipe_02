// Cas d'usage : supprimer la fiche d'un passeur (droit à l'effacement, voir docs/effacement.md).
import '../repositories/passeurs_repository.dart';
import 'lire_passeur.dart';

class SupprimerPasseur {
  SupprimerPasseur(this._repository);

  final PasseursRepository _repository;

  Future<void> call(int id) async {
    if (await _repository.lire(id) == null) throw passeurIntrouvable;
    await _repository.supprimer(id);
  }
}
