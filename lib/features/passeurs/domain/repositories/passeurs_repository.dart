// Contrat d'accès aux passeurs : la couche data l'implémente, le domaine ne connaît que lui.
import '../entities/passeur.dart';

abstract interface class PasseursRepository {
  /// Enregistre un nouveau passeur et le renvoie avec son identifiant.
  Future<Passeur> ajouter(Passeur passeur);

  /// Tous les passeurs, triés par pseudonyme.
  Future<List<Passeur>> lireTous();

  Future<bool> existePseudonyme(String pseudonyme);
}
