// Lexique : tous les libellés du monde affichés par plusieurs écrans. Le domaine ne connaît que les codes.
import '../../features/passeurs/domain/entities/passeur.dart';
import '../../features/passeurs/domain/entities/voie.dart';

abstract final class Lexique {
  static const titreRegistre = 'Registre du comptoir';
  static const aucunPasseur = 'Aucun passeur inscrit.';
  static const inscrireUnPasseur = 'Inscrire un passeur';
  static const nouveauPasseur = 'Nouveau passeur';
  static const pseudonyme = 'Pseudonyme';
  static const voieDuPasseur = 'Voie';
  static const inscrire = 'Inscrire';
  static const annuler = 'Annuler';

  /// Mention d'information visible (art. 13 du RGPD).
  static const mentionInformation =
      'Ce registre ne contient que des pseudonymes fictifs, conservés le temps '
      'd’une saison des brumes. Vous pouvez demander au greffe l’effacement '
      'd’une fiche (art. 13 et 17 du RGPD).';

  static String voie(Voie voie) => switch (voie) {
    Voie.veneur => 'Veneur',
    Voie.pisteur => 'Pisteur',
    Voie.lanternier => 'Lanternier',
    Voie.heraut => 'Héraut',
  };

  /// Ligne de résumé d'un passeur : voie, rang et souffle.
  static String resume(Passeur passeur) =>
      '${voie(passeur.voie)} · Rang ${passeur.rang} · Souffle ${passeur.souffleActuel}';
}
