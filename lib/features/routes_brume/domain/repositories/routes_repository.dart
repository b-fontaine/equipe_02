// Contrat d'accès aux routes : la couche data l'implémente, le domaine ne connaît que lui.
import '../entities/route_brume.dart';

abstract interface class RoutesRepository {
  /// Enregistre une nouvelle route et la renvoie avec son identifiant.
  Future<RouteBrume> ajouter(RouteBrume route);

  /// Toutes les routes, dans l'ordre d'ouverture.
  Future<List<RouteBrume>> lireToutes();

  /// La route portant cet identifiant, ou null si elle n'existe pas.
  Future<RouteBrume?> lire(int id);
}
