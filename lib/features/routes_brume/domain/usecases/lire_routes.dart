// Cas d'usage : lire toutes les routes (ouvert à tous les rôles).
import '../entities/route_brume.dart';
import '../repositories/routes_repository.dart';

class LireRoutes {
  LireRoutes(this._repository);

  final RoutesRepository _repository;

  Future<List<RouteBrume>> call() => _repository.lireToutes();
}
