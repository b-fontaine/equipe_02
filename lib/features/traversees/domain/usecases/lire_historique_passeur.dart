// Cas d'usage : lire l'historique des traversées d'un passeur (ouvert à tous les rôles).
import '../entities/traversee.dart';
import '../repositories/traversees_repository.dart';

class LireHistoriquePasseur {
  LireHistoriquePasseur(this._repository);

  final TraverseesRepository _repository;

  /// Les traversées du passeur, les plus récentes d'abord.
  Future<List<Traversee>> call(int passeurId) =>
      _repository.lireDuPasseur(passeurId);
}
