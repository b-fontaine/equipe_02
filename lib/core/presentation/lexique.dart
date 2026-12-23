// Lexique : tous les libellés du monde affichés par plusieurs écrans. Le domaine ne connaît que les codes.
import '../../features/passeurs/domain/entities/passeur.dart';
import '../../features/passeurs/domain/entities/voie.dart';
import '../domain/roles/require_role.dart';
import '../domain/roles/role.dart';

abstract final class Lexique {
  static const titreRegistre = 'Registre du comptoir';
  static const aucunPasseur = 'Aucun passeur inscrit.';
  static const inscrireUnPasseur = 'Inscrire un passeur';
  static const nouveauPasseur = 'Nouveau passeur';
  static const pseudonyme = 'Pseudonyme';
  static const proprietaireFacultatif =
      'Identifiant du propriétaire (facultatif)';
  static const voieDuPasseur = 'Voie';
  static const inscrire = 'Inscrire';
  static const annuler = 'Annuler';
  static const enregistrer = 'Enregistrer';
  static const supprimer = 'Supprimer';
  static const fiche = 'Fiche du passeur';
  static const modifierLePseudonyme = 'Modifier le pseudonyme';
  static const supprimerLaFiche = 'Supprimer la fiche';
  static const supprimerCetteFiche = 'Supprimer cette fiche ?';
  static const avertissementSuppression =
      'La fiche du passeur et toutes ses données seront effacées '
      'définitivement.';

  static String ficheVoie(Voie v) => 'Voie : ${voie(v)}';
  static String ficheRang(int rang) => 'Rang : $rang · ${nomDuRang(rang)}';
  static String ficheRenom(int renom) => 'Renom : $renom';
  static String ficheSouffle(int souffle) => 'Souffle : $souffle';

  /// Mention d'information visible (art. 13 du RGPD).
  static const mentionInformation =
      'Ce registre ne contient que des pseudonymes fictifs, conservés le temps '
      'd’une saison des brumes. Vous pouvez demander au greffe l’effacement '
      'd’une fiche (art. 13 et 17 du RGPD).';

  static String role(Role role) => switch (role) {
    Role.greffier => 'Greffier',
    Role.passeur => 'Passeur',
  };

  /// Message affiché quand la garde `RequireRole` refuse une action.
  static String accesRefuse(AccesRefuse refus) {
    final roles = refus.rolesAutorises.map(role).join(' ou ');
    final proprietaire = refus.proprietairePossible
        ? ' ou au propriétaire de la fiche'
        : '';
    return 'Accès refusé : action réservée au rôle $roles$proprietaire.';
  }

  static String voie(Voie voie) => switch (voie) {
    Voie.veneur => 'Veneur',
    Voie.pisteur => 'Pisteur',
    Voie.lanternier => 'Lanternier',
    Voie.heraut => 'Héraut',
  };

  /// Ligne de résumé d'un passeur : voie, rang et souffle.
  static String resume(Passeur passeur) =>
      '${voie(passeur.voie)} · Rang ${passeur.rang} · Souffle ${passeur.souffleActuel}';

  /// Nom du monde pour chacun des cinq rangs.
  static String nomDuRang(int rang) => switch (rang) {
    1 => 'Marcheur',
    2 => 'Guetteur',
    3 => 'Passeur-lige',
    4 => 'Maître des brumes',
    5 => 'Gardien de Cendrelune',
    _ => 'Rang inconnu',
  };
}
