// Contrat d'accès aux passeurs : la couche data l'implémente, le domaine ne connaît que lui.
import '../entities/passeur.dart';

abstract interface class PasseursRepository {
  /// Enregistre un nouveau passeur et le renvoie avec son identifiant.
  Future<Passeur> ajouter(Passeur passeur);

  /// Tous les passeurs, triés par pseudonyme.
  Future<List<Passeur>> lireTous();

  Future<bool> existePseudonyme(String pseudonyme);

  /// La fiche portant cet identifiant, ou null si elle n'existe pas.
  Future<Passeur?> lire(int id);

  /// Remplace les valeurs de la fiche qui porte l'identifiant de [passeur].
  Future<void> mettreAJour(Passeur passeur);

  Future<void> supprimer(int id);
}
