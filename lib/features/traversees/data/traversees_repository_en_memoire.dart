// Implémentation en mémoire du registre des traversées (séance 3, avant la migration Drift).
import '../domain/entities/traversee.dart';
import '../domain/repositories/traversees_repository.dart';

class TraverseesRepositoryEnMemoire implements TraverseesRepository {
  final List<Traversee> _traversees = [];

  @override
  Future<void> enregistrer(Traversee traversee) async {
    _traversees.insert(0, traversee);
  }

  @override
  Future<List<Traversee>> listerToutes() async =>
      List.unmodifiable(_traversees);
}
