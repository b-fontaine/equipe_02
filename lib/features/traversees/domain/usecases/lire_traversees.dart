// Cas d'usage : lire l'historique des traversées enregistrées.
import '../entities/traversee.dart';
import '../repositories/traversees_repository.dart';

class LireTraversees {
  const LireTraversees(this._repository);

  final TraverseesRepository _repository;

  Future<List<Traversee>> call() => _repository.listerToutes();
}
