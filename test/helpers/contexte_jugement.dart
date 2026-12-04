// Contexte partagé par les étapes BDD du jugement d'une traversée, avec un repository en mémoire.
import 'package:projet_fil_rouge/features/traversees/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/traversees/domain/repositories/traversees_repository.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';

class TraverseesRepositoryEnMemoire implements TraverseesRepository {
  final List<Traversee> _traversees = [];

  @override
  Future<void> enregistrer(Traversee traversee) async {
    _traversees.add(traversee);
  }

  @override
  Future<List<Traversee>> listerToutes() async =>
      List.unmodifiable(_traversees);
}

class ContexteJugement {
  TraverseesRepositoryEnMemoire repository = TraverseesRepositoryEnMemoire();
  Passeur? passeur;
  RouteBrume? route;
  Traversee? derniereTraversee;

  void reinitialiser() {
    repository = TraverseesRepositoryEnMemoire();
    passeur = null;
    route = null;
    derniereTraversee = null;
  }

  void definirPasseur(Voie voie, int rang) {
    reinitialiser();
    passeur = Passeur(
      nom: 'Passeur-BDD',
      voie: voie,
      rang: rang,
      renom: 0,
      souffleActuel: voie.souffleMaximum(rang),
      proprietaire: 'pseudo-demo-1',
    );
  }

  void definirRoute(String codeNature, int peril) {
    route = RouteBrume(
      titre: 'Route-BDD',
      nature: NaturePeril.depuisCode(codeNature),
      peril: peril,
      usure: 6,
      renomPromis: 100,
    );
  }

  Future<void> jugerAvecEclat(int eclat) async {
    final p = passeur;
    final r = route;
    if (p == null || r == null) {
      throw StateError(
        'Passeur et route doivent être définis avant le jugement',
      );
    }
    final casUsage = JugerUneTraversee(repository);
    derniereTraversee = await casUsage(passeur: p, route: r, eclat: eclat);
  }
}

final contexteJugement = ContexteJugement();
