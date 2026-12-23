// Cas d'usage : importer des passeurs depuis un fichier CSV et rendre compte des lignes rejetées.
// Réservé au greffier. Colonnes : pseudonyme, voie, et proprietaire (facultative).
import 'dart:math';

import 'package:equatable/equatable.dart';

import '../../../../core/domain/erreur_metier.dart';
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';
import '../entities/voie.dart';
import '../regles/csv.dart';
import '../regles/pseudonyme.dart';
import '../repositories/passeurs_repository.dart';
import '../services/selecteur_de_fichier_csv.dart';

/// Taille maximale d'un fichier CSV, en caractères (environ 100 Ko).
const tailleMaximaleCsv = 100000;

/// Une ligne du fichier qui n'a pas été importée, et pourquoi.
class LigneRejetee extends Equatable {
  const LigneRejetee({required this.numero, required this.motif});

  final int numero;
  final String motif;

  @override
  List<Object?> get props => [numero, motif];
}

class RapportImport extends Equatable {
  const RapportImport({required this.importes, required this.rejetees});

  final int importes;
  final List<LigneRejetee> rejetees;

  /// Nombre de lignes de données lues (l'en-tête et les lignes vides ne comptent pas).
  int get lignesLues => importes + rejetees.length;

  @override
  List<Object?> get props => [importes, rejetees];
}

class ImporterPasseursCsv {
  ImporterPasseursCsv(this._repository, this._utilisateur, this._selecteur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;
  final SelecteurDeFichierCsv _selecteur;

  /// Fait choisir un fichier puis l'importe ; renvoie null si le choix est annulé.
  Future<RapportImport?> call() async {
    garde.verifier(_utilisateur);
    final contenu = await _selecteur.choisir();
    return contenu == null ? null : importerContenu(contenu);
  }

  /// Importe le [contenu] d'un fichier CSV, ou lève [AccesRefuse] si le rôle courant n'est pas autorisé.
  Future<RapportImport> importerContenu(String contenu) async {
    garde.verifier(_utilisateur);
    if (contenu.length > tailleMaximaleCsv) {
      throw const ErreurMetier(
        code: 'fichier_trop_gros',
        message: 'Le fichier dépasse la taille maximale de 100 Ko.',
      );
    }
    final lignes = decouperCsv(contenu);
    if (lignes.isEmpty) {
      throw const ErreurMetier(
        code: 'fichier_vide',
        message: 'Le fichier est vide.',
      );
    }
    final entete = [for (final c in lignes.first.champs) c.toLowerCase()];
    final colonnePseudonyme = entete.indexOf('pseudonyme');
    final colonneVoie = entete.indexOf('voie');
    final colonneProprietaire = entete.indexOf('proprietaire');
    if (colonnePseudonyme < 0 || colonneVoie < 0) {
      throw const ErreurMetier(
        code: 'entete_invalide',
        message:
            'La première ligne du fichier doit nommer les colonnes '
            '« pseudonyme » et « voie ».',
      );
    }
    final colonnesRequises = max(colonnePseudonyme, colonneVoie);
    final vus = <String>{};
    final rejetees = <LigneRejetee>[];
    var importes = 0;
    for (final ligne in lignes.skip(1)) {
      final motif = await _importer(
        ligne.champs,
        colonnesRequises: colonnesRequises,
        colonnePseudonyme: colonnePseudonyme,
        colonneVoie: colonneVoie,
        colonneProprietaire: colonneProprietaire,
        vus: vus,
      );
      if (motif == null) {
        importes++;
      } else {
        rejetees.add(LigneRejetee(numero: ligne.numero, motif: motif));
      }
    }
    return RapportImport(importes: importes, rejetees: rejetees);
  }

  /// Importe une ligne ; renvoie le motif du rejet, ou null si la ligne est importée.
  Future<String?> _importer(
    List<String> champs, {
    required int colonnesRequises,
    required int colonnePseudonyme,
    required int colonneVoie,
    required int colonneProprietaire,
    required Set<String> vus,
  }) async {
    if (champs.length <= colonnesRequises) return 'colonnes manquantes';
    final String pseudonyme;
    try {
      pseudonyme = normaliserPseudonyme(champs[colonnePseudonyme]);
    } on ErreurMetier catch (refus) {
      return refus.message;
    }
    final voie = Voie.depuisCode(champs[colonneVoie]);
    if (voie == null) return 'voie inconnue « ${champs[colonneVoie]} »';
    if (vus.contains(pseudonyme)) return 'pseudonyme répété dans le fichier';
    if (await _repository.existePseudonyme(pseudonyme)) {
      return 'pseudonyme déjà pris';
    }
    final proprietaire =
        colonneProprietaire >= 0 && colonneProprietaire < champs.length
        ? champs[colonneProprietaire]
        : '';
    await _repository.ajouter(
      Passeur(
        pseudonyme: pseudonyme,
        voie: voie,
        rang: 1,
        renom: 0,
        souffleActuel: voie.souffleRang1,
        proprietaireId: proprietaire.isEmpty ? null : proprietaire,
      ),
    );
    vus.add(pseudonyme);
    return null;
  }
}
