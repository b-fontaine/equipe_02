// Tests unitaires du TraverseesCubit (blocTest) avec un cas d'usage sur repository en mémoire.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/traversees/domain/repositories/traversees_repository.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/lire_traversees.dart';
import 'package:projet_fil_rouge/features/traversees/presentation/traversees_cubit.dart';
import 'package:projet_fil_rouge/features/traversees/presentation/traversees_state.dart';

class _FakeTraverseesRepository implements TraverseesRepository {
  final List<Traversee> _items = [];

  @override
  Future<void> enregistrer(Traversee traversee) async {
    _items.insert(0, traversee);
  }

  @override
  Future<List<Traversee>> listerToutes() async => List.unmodifiable(_items);
}

void main() {
  late _FakeTraverseesRepository repository;
  late TraverseesCubit cubit;

  setUp(() {
    repository = _FakeTraverseesRepository();
    cubit = TraverseesCubit(
      jugerUneTraversee: JugerUneTraversee(repository),
      lireTraversees: LireTraversees(repository),
    );
  });

  tearDown(() => cubit.close());

  blocTest<TraverseesCubit, TraverseesState>(
    'charger émet TraverseesChargement puis TraverseesPret vide',
    build: () => cubit,
    act: (c) => c.charger(),
    expect: () => const [
      TraverseesChargement(),
      TraverseesPret(historique: []),
    ],
  );

  blocTest<TraverseesCubit, TraverseesState>(
    'juger calcule le total 17 et l’issue tenue pour veneur rang 1, bete péril 17, éclat 11',
    build: () => cubit,
    act: (c) => c.juger(
      voie: Voie.veneur,
      rang: 1,
      nature: NaturePeril.bete,
      peril: 17,
      eclat: 11,
    ),
    verify: (c) {
      final etat = c.state as TraverseesPret;
      expect(etat.derniereTraversee?.total, 17);
      expect(etat.derniereTraversee?.issue, IssueTraversee.tenue);
      expect(etat.historique, hasLength(1));
    },
  );

  blocTest<TraverseesCubit, TraverseesState>(
    'juger calcule le total 16 et l’issue rompue pour éclat 10',
    build: () => cubit,
    act: (c) => c.juger(
      voie: Voie.veneur,
      rang: 1,
      nature: NaturePeril.bete,
      peril: 17,
      eclat: 10,
    ),
    verify: (c) {
      final etat = c.state as TraverseesPret;
      expect(etat.derniereTraversee?.total, 16);
      expect(etat.derniereTraversee?.issue, IssueTraversee.rompue);
    },
  );
}
