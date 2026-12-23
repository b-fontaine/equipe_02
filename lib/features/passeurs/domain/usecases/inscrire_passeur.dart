// Cas d'usage : inscrire un passeur au rang 1, avec le souffle de départ de sa voie.
import '../../../../core/domain/erreur_metier.dart';
import '../entities/passeur.dart';
import '../entities/voie.dart';
import '../repositories/passeurs_repository.dart';

class InscrirePasseur {
  InscrirePasseur(this._repository);

  static const longueurMaximale = 40;

  final PasseursRepository _repository;

  Future<Passeur> call({
    required String pseudonyme,
    required Voie voie,
    String? proprietaireId,
  }) async {
    final propre = pseudonyme.trim();
    if (propre.isEmpty || propre.length > longueurMaximale) {
      throw const ErreurMetier(
        code: 'pseudonyme_invalide',
        message:
            'Le pseudonyme doit comporter de 1 à $longueurMaximale caractères.',
      );
    }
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
