// Racine de l'interface : thème, cubits partagés et page d'accueil.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'accueil_page.dart';
import 'core/di/injection.dart';
import 'core/presentation/lexique.dart';
import 'core/presentation/role_cubit.dart';
import 'core/presentation/theme/theme_lunaire.dart';
import 'features/demonstration/presentation/demonstration_cubit.dart';
import 'features/passeurs/presentation/import_csv_cubit.dart';
import 'features/passeurs/presentation/passeurs_cubit.dart';
import 'features/passeurs/presentation/surveillance_cubit.dart';
import 'features/routes_brume/presentation/routes_cubit.dart';
import 'features/traversees/presentation/traversees_cubit.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<RoleCubit>()),
        BlocProvider(create: (_) => sl<DemonstrationCubit>()),
        BlocProvider(create: (_) => sl<ImportCsvCubit>()),
        BlocProvider(create: (_) => sl<PasseursCubit>()..charger()),
        BlocProvider(create: (_) => sl<SurveillanceCubit>()..charger()),
        BlocProvider(create: (_) => sl<RoutesCubit>()..charger()),
        BlocProvider(create: (_) => sl<TraverseesCubit>()..charger()),
      ],
      child: MaterialApp(
        title: Lexique.titreRegistre,
        theme: ThemeLunaire.sombre(),
        // Libellés internes de Material (boutons, infobulles, dates) en français.
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const AccueilPage(),
      ),
    );
  }
}
