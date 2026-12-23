// Cubit de l'import CSV : fait choisir le fichier, l'importe et garde le rapport.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/erreur_metier.dart';
import '../../../core/domain/roles/require_role.dart';
import '../../../core/presentation/lexique.dart';
import '../domain/usecases/importer_passeurs_csv.dart';
import 'import_csv_state.dart';

class ImportCsvCubit extends Cubit<ImportCsvState> {
  ImportCsvCubit({required this._importerPasseursCsv})
    : super(const ImportAucun());

  final ImporterPasseursCsv _importerPasseursCsv;

  Future<void> importer() async {
    emit(const ImportEnCours());
    try {
      final rapport = await _importerPasseursCsv();
      emit(rapport == null ? const ImportAucun() : ImportTermine(rapport));
    } on AccesRefuse catch (refus) {
      emit(ImportRefuse(Lexique.accesRefuse(refus)));
    } on ErreurMetier catch (refus) {
      emit(ImportRefuse(refus.message));
    } on Exception catch (e) {
      emit(ImportRefuse('Import impossible : $e'));
    }
  }
}
