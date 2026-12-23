// Cas d'usage : lire tous les passeurs du registre (ouvert à tous les rôles).
import '../entities/passeur.dart';
import '../repositories/passeurs_repository.dart';

class LirePasseurs {
  LirePasseurs(this._repository);

  final PasseursRepository _repository;

  Future<List<Passeur>> call() => _repository.lireTous();
}
