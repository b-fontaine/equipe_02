// Implémentation du contrat RoutesRepository avec la base drift.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/nature_peril.dart';
import '../domain/entities/route_brume.dart';
import '../domain/repositories/routes_repository.dart';

class RoutesRepositoryDrift implements RoutesRepository {
  RoutesRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<RouteBrume> ajouter(RouteBrume route) async {
    final ligne = await _base
        .into(_base.routes)
        .insertReturning(
          RoutesCompanion.insert(
            nature: route.nature.name,
            peril: route.peril,
            usure: route.usure,
            renomPromis: route.renomPromis,
          ),
        );
    return _versEntite(ligne);
  }

  @override
  Future<List<RouteBrume>> lireToutes() async {
    final requete = _base.select(_base.routes)
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    final lignes = await requete.get();
    return lignes.map(_versEntite).toList();
  }

  @override
  Future<RouteBrume?> lire(int id) async {
    final requete = _base.select(_base.routes)..where((t) => t.id.equals(id));
    final ligne = await requete.getSingleOrNull();
    return ligne == null ? null : _versEntite(ligne);
  }

  RouteBrume _versEntite(RouteLigne ligne) => RouteBrume(
    id: ligne.id,
    nature: NaturePeril.depuisCode(ligne.nature)!,
    peril: ligne.peril,
    usure: ligne.usure,
    renomPromis: ligne.renomPromis,
  );
}
