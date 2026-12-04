// Cas d'usage : juger une traversée et l'inscrire au registre.
import '../entities/passeur.dart';
import '../entities/route_brume.dart';
import '../entities/traversee.dart';
import '../regles/juger_traversee.dart';
import '../repositories/traversees_repository.dart';

class JugerUneTraversee {
  const JugerUneTraversee(this._repository);

  final TraverseesRepository _repository;

  Future<Traversee> call({
    required Passeur passeur,
    required RouteBrume route,
    required int eclat,
  }) async {
    final traversee = jugerTraversee(passeur, route, eclat);
    await _repository.enregistrer(traversee);
    return traversee;
  }
}
