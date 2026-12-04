// Racine de l'interface : thème, cubits partagés et page d'accueil.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection.dart';
import 'core/presentation/role_cubit.dart';
import 'features/jets/presentation/jets_cubit.dart';
import 'features/jets/presentation/jets_page.dart';
import 'features/traversees/presentation/traversees_cubit.dart';
import 'features/traversees/presentation/traversees_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<RoleCubit>()),
        BlocProvider(create: (_) => sl<JetsCubit>()..charger()),
        BlocProvider(create: (_) => sl<TraverseesCubit>()..charger()),
      ],
      child: MaterialApp(
        title: 'Les Marches de Cendrelune',
        theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.indigo)),
        // Libellés internes de Material (boutons, infobulles, dates) en français.
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const _Accueil(),
      ),
    );
  }
}

class _Accueil extends StatefulWidget {
  const _Accueil();

  @override
  State<_Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<_Accueil> {
  int _onglet = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _onglet == 0 ? const JetsPage() : const TraverseesPage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _onglet,
        onDestinationSelected: (index) => setState(() => _onglet = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.casino_outlined),
            selectedIcon: Icon(Icons.casino),
            label: 'Jets',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Traversées',
          ),
        ],
      ),
    );
  }
}
