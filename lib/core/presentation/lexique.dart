// Lexique : tous les libellés du monde affichés par plusieurs écrans. Le domaine ne connaît que les codes.
import '../../features/demonstration/domain/usecases/charger_jeu_de_demonstration.dart';
import '../../features/passeurs/domain/entities/passeur.dart';
import '../../features/passeurs/domain/entities/surveillance.dart';
import '../../features/passeurs/domain/entities/voie.dart';
import '../../features/passeurs/domain/usecases/importer_passeurs_csv.dart';
import '../../features/routes_brume/domain/entities/nature_peril.dart';
import '../../features/routes_brume/domain/entities/route_brume.dart';
import '../../features/traversees/domain/entities/issue_traversee.dart';
import '../../features/traversees/domain/entities/traversee.dart';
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

  static const titreRoutes = 'Routes ouvertes';
  static const aucuneRoute = 'Aucune route ouverte.';
  static const ouvrirUneRoute = 'Ouvrir une route';
  static const nouvelleRoute = 'Nouvelle route';
  static const ouvrir = 'Ouvrir';
  static const natureDuPeril = 'Nature du péril';
  static const peril = 'Péril';
  static const usure = 'Usure';
  static const renomPromis = 'Renom promis';
  static const ongletPasseurs = 'Passeurs';
  static const ongletRoutes = 'Routes';
  static const nombreInvalide = 'Saisissez un nombre entier.';

  static const titreTraversees = 'Traversées jugées';
  static const aucuneTraversee = 'Aucune traversée jugée.';
  static const jugerLaTraversee = 'Juger la traversée';
  static const passeurAJuger = 'Passeur à juger';
  static const routeATraverser = 'Route à traverser';
  static const eclatDeLaLune = 'Éclat de la lune';
  static const choisirPasseurEtRoute = 'Choisissez un passeur et une route.';
  static const historique = 'Historique';
  static const ongletTraversees = 'Traversées';

  static String issue(IssueTraversee issue) => switch (issue) {
    IssueTraversee.tenue => 'Passage tenu',
    IssueTraversee.rompue => 'Passage rompu',
    IssueTraversee.tenuePleineLune => 'Passage tenu (pleine cendrelune)',
    IssueTraversee.rompueLuneNoire => 'Passage rompu (lune noire)',
  };

  /// Résultat du dernier jugement, affiché en grand.
  static String dernierJugement(Traversee traversee) =>
      'Total : ${traversee.total} · ${issue(traversee.issue)}';

  /// Détail du dernier jugement : souffle perdu et renom gagné.
  static String detailJugement(Traversee traversee) =>
      'Souffle perdu : ${traversee.soufflePerdu} · '
      'Renom gagné : ${traversee.renomGagne}';

  /// Annonce d'un changement de rang, ou null si le rang n'a pas changé.
  static String? nouveauRang(Traversee traversee) =>
      traversee.rangApres == traversee.rangAvant
      ? null
      : 'Nouveau rang : ${traversee.rangApres} · ${nomDuRang(traversee.rangApres)}';

  /// Ligne de l'historique : éclat, total et issue.
  static String resumeTraversee(Traversee traversee) =>
      'Éclat ${traversee.eclat} · Total ${traversee.total} · '
      '${issue(traversee.issue)}';

  /// Libellé d'une route dans une liste de choix.
  static String choixDeRoute(RouteBrume route) =>
      'Route n° ${route.id} · ${nature(route.nature)} · Péril ${route.peril}';

  static String nature(NaturePeril nature) => switch (nature) {
    NaturePeril.bete => 'Bête',
    NaturePeril.terrain => 'Terrain',
    NaturePeril.mirage => 'Mirage',
    NaturePeril.faction => 'Faction',
  };

  /// Ligne de résumé d'une route : nature, péril, usure et renom promis.
  static String resumeRoute(RouteBrume route) =>
      '${nature(route.nature)} · Péril ${route.peril} · '
      'Usure ${route.usure} · Renom promis ${route.renomPromis}';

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

  /// Ligne de résumé d'un passeur : voie, rang et souffle, avec « Épuisé » à 0 souffle.
  static String resume(Passeur passeur) =>
      '${voie(passeur.voie)} · Rang ${passeur.rang} · '
      'Souffle ${passeur.souffleActuel}'
      '${passeur.souffleActuel == 0 ? ' · $epuise' : ''}';

  static const aSurveiller = 'À surveiller';
  static const importerDesPasseursCsv = 'Importer des passeurs (CSV)';
  static const rapportDImport = 'Rapport d’import';
  static const fermer = 'Fermer';

  /// Résumé du rapport d'import, avec les accords au pluriel.
  static String resumeImport(RapportImport rapport) {
    final n = rapport.importes;
    final m = rapport.rejetees.length;
    return '$n passeur${n > 1 ? 's' : ''} importé${n > 1 ? 's' : ''}, '
        '$m ligne${m > 1 ? 's' : ''} rejetée${m > 1 ? 's' : ''}';
  }

  static String ligneRejetee(LigneRejetee ligne) =>
      'Ligne ${ligne.numero} : ${ligne.motif}';
  static const chargerLeJeuDeDemonstration = 'Charger le jeu de démonstration';

  static String jeuCharge(ResumeDemonstration resume) =>
      'Jeu de démonstration chargé : ${resume.passeurs} passeurs, '
      '${resume.routes} routes, ${resume.traversees} traversées.';
  static const rienASurveiller = 'Aucun passeur à surveiller.';
  static const historiqueDesTraversees = 'Historique des traversées';
  static const aucuneTraverseePourCePasseur =
      'Aucune traversée pour ce passeur.';

  /// Passeurs épuisés, par pseudonyme.
  static String epuises(List<Passeur> passeurs) =>
      'Épuisés : ${passeurs.map((p) => p.pseudonyme).join(', ')}';

  /// Passeurs proches d'un nouveau rang, avec le renom qui leur manque.
  static String prochesDuRang(List<PasseurProche> proches) =>
      'Proches d’un nouveau rang : '
      '${proches.map((p) => '${p.passeur.pseudonyme} (encore ${p.renomRestant})').join(', ')}';

  static String numeroDeRoute(int id) => 'Route n° $id';

  /// Détail d'une ligne de l'historique d'un passeur.
  static String detailHistorique(Traversee traversee) =>
      'Éclat ${traversee.eclat} · Total ${traversee.total} · '
      'Souffle perdu ${traversee.soufflePerdu} · '
      'Renom gagné ${traversee.renomGagne}'
      '${traversee.rangApres == traversee.rangAvant ? '' : ' · Rang ${traversee.rangAvant} → ${traversee.rangApres}'}';

  static const epuise = 'Épuisé';
  static const accorderUnRepos = 'Accorder un repos';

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
