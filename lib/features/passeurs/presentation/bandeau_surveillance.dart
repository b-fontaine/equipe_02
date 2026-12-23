// Bandeau « À surveiller » du registre : les passeurs épuisés et ceux qui vont changer de rang.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/lexique.dart';
import 'surveillance_cubit.dart';
import 'surveillance_state.dart';

class BandeauSurveillance extends StatelessWidget {
  const BandeauSurveillance({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveillanceCubit, SurveillanceState>(
      builder: (context, state) => switch (state) {
        SurveillanceChargement() ||
        SurveillanceErreur() => const SizedBox.shrink(),
        SurveillancePrete(:final surveillance) => Card(
          margin: const .fromLTRB(16, 8, 16, 0),
          child: Padding(
            padding: const .all(12),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  Lexique.aSurveiller,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (surveillance.estVide) const Text(Lexique.rienASurveiller),
                if (surveillance.epuises.isNotEmpty)
                  Text(Lexique.epuises(surveillance.epuises)),
                if (surveillance.proches.isNotEmpty)
                  Text(Lexique.prochesDuRang(surveillance.proches)),
              ],
            ),
          ),
        ),
      },
    );
  }
}
