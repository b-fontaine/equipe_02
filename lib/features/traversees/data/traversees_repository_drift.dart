// Implémentation du contrat TraverseesRepository avec la base drift.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../../passeurs/domain/entities/passeur.dart';
import '../domain/entities/issue_traversee.dart';
import '../domain/entities/traversee.dart';
import '../domain/repositories/traversees_repository.dart';

class TraverseesRepositoryDrift implements TraverseesRepository {
  TraverseesRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<Traversee> enregistrerJugement(
    Traversee traversee,
    Passeur passeurApres,
  ) => _base.transaction(() async {
    final ligne = await _base
        .into(_base.traversees)
        .insertReturning(
          TraverseesCompanion.insert(
            passeurId: traversee.passeurId,
            routeId: traversee.routeId,
            eclat: traversee.eclat,
            total: traversee.total,
            issue: traversee.issue.code,
            soufflePerdu: traversee.soufflePerdu,
            renomGagne: traversee.renomGagne,
            rangAvant: traversee.rangAvant,
            rangApres: traversee.rangApres,
            jugeLe: traversee.jugeLe.toUtc(),
          ),
        );
    await (_base.update(
      _base.passeurs,
    )..where((t) => t.id.equals(passeurApres.id!))).write(
      PasseursCompanion(
        rang: Value(passeurApres.rang),
        renom: Value(passeurApres.renom),
        souffleActuel: Value(passeurApres.souffleActuel),
      ),
    );
    return _versEntite(ligne);
  });

  @override
  Future<List<Traversee>> lireToutes() => _lire();

  @override
  Future<List<Traversee>> lireDuPasseur(int passeurId) =>
      _lire(passeurId: passeurId);

  Future<List<Traversee>> _lire({int? passeurId}) async {
    final requete = _base.select(_base.traversees)
      ..orderBy([
        (t) => OrderingTerm.desc(t.jugeLe),
        (t) => OrderingTerm.desc(t.id),
      ]);
    if (passeurId != null) {
      requete.where((t) => t.passeurId.equals(passeurId));
    }
    final lignes = await requete.get();
    return lignes.map(_versEntite).toList();
  }

  Traversee _versEntite(TraverseeLigne ligne) => Traversee(
    id: ligne.id,
    passeurId: ligne.passeurId,
    routeId: ligne.routeId,
    eclat: ligne.eclat,
    total: ligne.total,
    issue: IssueTraversee.depuisCode(ligne.issue)!,
    soufflePerdu: ligne.soufflePerdu,
    renomGagne: ligne.renomGagne,
    rangAvant: ligne.rangAvant,
    rangApres: ligne.rangApres,
    jugeLe: ligne.jugeLe.toUtc(),
  );
}
