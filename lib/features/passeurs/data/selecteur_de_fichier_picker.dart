// Choix d'un fichier CSV avec file_picker (explorateur de fichiers, ou fenêtre du navigateur sur le web).
import 'dart:convert';

import 'package:file_picker/file_picker.dart';

import '../../../core/domain/erreur_metier.dart';
import '../domain/services/selecteur_de_fichier_csv.dart';
import '../domain/usecases/importer_passeurs_csv.dart';

class SelecteurDeFichierPicker implements SelecteurDeFichierCsv {
  @override
  Future<String?> choisir() async {
    final fichier = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['csv'],
    );
    if (fichier == null) return null;
    // Contrôle de la taille avant de lire le fichier en mémoire.
    final taille = await fichier.length();
    if (taille != null && taille > tailleMaximaleCsv) {
      throw const ErreurMetier(
        code: 'fichier_trop_gros',
        message: 'Le fichier dépasse la taille maximale de 100 Ko.',
      );
    }
    try {
      return utf8.decode(await fichier.readAsBytes());
    } on FormatException {
      throw const ErreurMetier(
        code: 'encodage_invalide',
        message: 'Le fichier doit être encodé en UTF-8.',
      );
    }
  }
}
