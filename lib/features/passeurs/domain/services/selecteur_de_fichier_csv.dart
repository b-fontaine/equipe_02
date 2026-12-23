// Contrat du choix d'un fichier CSV : le domaine ne connaît ni l'explorateur de fichiers ni le navigateur.

abstract interface class SelecteurDeFichierCsv {
  /// Le texte du fichier choisi par l'utilisateur, ou null s'il a annulé.
  Future<String?> choisir();
}
