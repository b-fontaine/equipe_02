// Contrat d'accès au registre des traversées (couche domain).
import '../entities/traversee.dart';

abstract interface class TraverseesRepository {
  Future<void> enregistrer(Traversee traversee);

  Future<List<Traversee>> listerToutes();
}
