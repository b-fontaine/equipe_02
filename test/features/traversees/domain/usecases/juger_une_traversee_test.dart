// Tests unitaires du cas d'usage JugerUneTraversee avec un repository en mémoire (fake).
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/traversees/domain/repositories/traversees_repository.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';

class _TraverseesRepositoryEnMemoire implements TraverseesRepository {
  final List<Traversee> _traversees = [];

  @override
  Future<void> enregistrer(Traversee traversee) async {
    _traversees.add(traversee);
  }

  @override
  Future<List<Traversee>> listerToutes() async =>
      List.unmodifiable(_traversees);
}

void main() {
  test(
    'juge la traversée et l’enregistre dans le repository en mémoire',
    () async {
      final repository = _TraverseesRepositoryEnMemoire();
      final casUsage = JugerUneTraversee(repository);
      const passeur = Passeur(
        nom: 'Passeur-Demo',
        voie: Voie.veneur,
        rang: 1,
        renom: 0,
        souffleActuel: 30,
        proprietaire: 'pseudo-demo-1',
      );
      const route = RouteBrume(
        titre: 'Route-Demo',
        nature: NaturePeril.bete,
        peril: 17,
        usure: 6,
        renomPromis: 100,
      );

      final traversee = await casUsage(
        passeur: passeur,
        route: route,
        eclat: 11,
      );

      expect(traversee.total, 17);
      expect(traversee.issue, IssueTraversee.tenue);
      expect(await repository.listerToutes(), [traversee]);
    },
  );
}
