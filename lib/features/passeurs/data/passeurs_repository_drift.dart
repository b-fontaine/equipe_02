// Implémentation du contrat PasseursRepository avec la base drift.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/passeur.dart';
import '../domain/entities/voie.dart';
import '../domain/repositories/passeurs_repository.dart';

class PasseursRepositoryDrift implements PasseursRepository {
  PasseursRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<Passeur> ajouter(Passeur passeur) async {
    final ligne = await _base
        .into(_base.passeurs)
        .insertReturning(
          PasseursCompanion.insert(
            pseudonyme: passeur.pseudonyme,
            voie: passeur.voie.name,
            rang: passeur.rang,
            renom: passeur.renom,
            souffleActuel: passeur.souffleActuel,
            proprietaireId: Value(passeur.proprietaireId),
          ),
        );
    return _versEntite(ligne);
  }

  @override
  Future<List<Passeur>> lireTous() async {
    final requete = _base.select(_base.passeurs)
      ..orderBy([(t) => OrderingTerm.asc(t.pseudonyme)]);
    final lignes = await requete.get();
    return lignes.map(_versEntite).toList();
  }

  @override
  Future<bool> existePseudonyme(String pseudonyme) async {
    final requete = _base.select(_base.passeurs)
      ..where((t) => t.pseudonyme.equals(pseudonyme))
      ..limit(1);
    return (await requete.get()).isNotEmpty;
  }

  @override
  Future<Passeur?> lire(int id) async {
    final requete = _base.select(_base.passeurs)..where((t) => t.id.equals(id));
    final ligne = await requete.getSingleOrNull();
    return ligne == null ? null : _versEntite(ligne);
  }

  @override
  Future<void> mettreAJour(Passeur passeur) =>
      (_base.update(
        _base.passeurs,
      )..where((t) => t.id.equals(passeur.id!))).write(
        PasseursCompanion(
          pseudonyme: Value(passeur.pseudonyme),
          voie: Value(passeur.voie.name),
          rang: Value(passeur.rang),
          renom: Value(passeur.renom),
          souffleActuel: Value(passeur.souffleActuel),
        ),
      );

  @override
  Future<void> supprimer(int id) =>
      (_base.delete(_base.passeurs)..where((t) => t.id.equals(id))).go();

  Passeur _versEntite(PasseurLigne ligne) => Passeur(
    id: ligne.id,
    pseudonyme: ligne.pseudonyme,
    voie: Voie.depuisCode(ligne.voie)!,
    rang: ligne.rang,
    renom: ligne.renom,
    souffleActuel: ligne.souffleActuel,
    proprietaireId: ligne.proprietaireId,
  );
}
