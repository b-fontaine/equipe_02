// Tests du SurveillanceCubit avec blocTest : charger ce que le greffier doit surveiller.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/surveillance.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/lire_passeurs_a_surveiller.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/surveillance_cubit.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/surveillance_state.dart';

import '../../../helpers/fausses_pieces.dart';

void main() {
  const epuise = Passeur(
    id: 1,
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 1,
    renom: 0,
    souffleActuel: 0,
  );

  blocTest<SurveillanceCubit, SurveillanceState>(
    'charger affiche le chargement, puis la surveillance',
    build: () => SurveillanceCubit(
      lirePasseursASurveiller: LirePasseursASurveiller(
        FaussePasseursRepository([epuise]),
      ),
    ),
    act: (cubit) => cubit.charger(),
    expect: () => [
      const SurveillanceChargement(),
      const SurveillancePrete(Surveillance(epuises: [epuise], proches: [])),
    ],
  );
}
