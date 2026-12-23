// Cas d'usage : lire toutes les traversées jugées (ouvert à tous les rôles).
import '../entities/traversee.dart';
import '../repositories/traversees_repository.dart';

class LireTraversees {
  LireTraversees(this._repository);

  final TraverseesRepository _repository;

  Future<List<Traversee>> call() => _repository.lireToutes();
}
