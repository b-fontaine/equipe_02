// États de l'import CSV : ce que le registre doit montrer après le choix d'un fichier.
import 'package:equatable/equatable.dart';

import '../domain/usecases/importer_passeurs_csv.dart';

sealed class ImportCsvState extends Equatable {
  const ImportCsvState();

  @override
  List<Object?> get props => [];
}

/// Aucun import en cours ni à montrer.
final class ImportAucun extends ImportCsvState {
  const ImportAucun();
}

/// Un fichier est en cours de choix ou d'import.
final class ImportEnCours extends ImportCsvState {
  const ImportEnCours();
}

/// Le fichier est importé : le rapport dit ce qui est entré et ce qui est rejeté.
final class ImportTermine extends ImportCsvState {
  const ImportTermine(this.rapport);

  final RapportImport rapport;

  @override
  List<Object?> get props => [rapport];
}

/// Le fichier est refusé en entier (accès, en-tête, taille, encodage…).
final class ImportRefuse extends ImportCsvState {
  const ImportRefuse(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
