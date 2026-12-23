// Cas d'usage : lire les passeurs à surveiller (ouvert à tous les rôles).
import '../entities/surveillance.dart';
import '../regles/rang.dart';
import '../repositories/passeurs_repository.dart';

class LirePasseursASurveiller {
  LirePasseursASurveiller(this._repository);

  final PasseursRepository _repository;

  Future<Surveillance> call() async {
    final passeurs = await _repository.lireTous();
    return Surveillance(
      epuises: [
        for (final passeur in passeurs)
          if (passeur.souffleActuel == 0) passeur,
      ],
      proches: [
        for (final passeur in passeurs)
          if (vaChangerDeRang(passeur.renom))
            PasseurProche(
              passeur: passeur,
              renomRestant: renomAvantProchainRang(passeur.renom)!,
            ),
      ],
    );
  }
}
