// Contrat d'accès aux traversées : la couche data l'implémente, le domaine ne connaît que lui.
import '../../../passeurs/domain/entities/passeur.dart';
import '../entities/traversee.dart';

abstract interface class TraverseesRepository {
  /// Enregistre la traversée et met à jour le passeur dans une seule opération :
  /// l'une ne va pas sans l'autre.
  Future<Traversee> enregistrerJugement(
    Traversee traversee,
    Passeur passeurApres,
  );

  /// Toutes les traversées, les plus récentes d'abord.
  Future<List<Traversee>> lireToutes();

  /// Les traversées d'un seul passeur, les plus récentes d'abord.
  Future<List<Traversee>> lireDuPasseur(int passeurId);
}
