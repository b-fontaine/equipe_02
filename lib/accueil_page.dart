// Page d'accueil : barre de navigation entre les écrans du comptoir.
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/presentation/lexique.dart';
import 'features/passeurs/presentation/passeurs_cubit.dart';
import 'features/passeurs/presentation/passeurs_page.dart';
import 'features/routes_brume/presentation/routes_page.dart';
import 'features/traversees/presentation/traversees_cubit.dart';
import 'features/traversees/presentation/traversees_page.dart';

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  static const _ongletPasseurs = 0;
  static const _ongletTraversees = 2;

  int _onglet = 0;

  void _choisir(int index) {
    setState(() => _onglet = index);
    // Les traversées ont pu changer le souffle des passeurs, et les passeurs
    // ou les routes ont pu changer depuis la dernière visite des traversées.
    if (index == _ongletPasseurs) {
      unawaited(context.read<PasseursCubit>().charger());
    } else if (index == _ongletTraversees) {
      unawaited(context.read<TraverseesCubit>().charger());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _onglet,
        children: const [PasseursPage(), RoutesPage(), TraverseesPage()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _onglet,
        onDestinationSelected: _choisir,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.groups),
            label: Lexique.ongletPasseurs,
          ),
          NavigationDestination(
            icon: Icon(Icons.route),
            label: Lexique.ongletRoutes,
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz),
            label: Lexique.ongletTraversees,
          ),
        ],
      ),
    );
  }
}
