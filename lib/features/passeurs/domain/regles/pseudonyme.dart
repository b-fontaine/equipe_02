// Règle du pseudonyme : de 1 à 40 caractères une fois les espaces retirés.
import '../../../../core/domain/erreur_metier.dart';

const longueurMaximalePseudonyme = 40;

/// Renvoie le pseudonyme sans les espaces autour, ou lève `pseudonyme_invalide`.
String normaliserPseudonyme(String saisie) {
  final propre = saisie.trim();
  if (propre.isEmpty || propre.length > longueurMaximalePseudonyme) {
    throw const ErreurMetier(
      code: 'pseudonyme_invalide',
      message:
          'Le pseudonyme doit comporter de 1 à $longueurMaximalePseudonyme caractères.',
    );
  }
  return propre;
}
