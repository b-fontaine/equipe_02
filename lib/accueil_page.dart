// Page d'accueil : barre de navigation entre les écrans du comptoir.
import 'package:material_ui/material_ui.dart';

import 'core/presentation/lexique.dart';
import 'features/passeurs/presentation/passeurs_page.dart';
import 'features/routes_brume/presentation/routes_page.dart';

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  int _onglet = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _onglet,
        children: const [PasseursPage(), RoutesPage()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _onglet,
        onDestinationSelected: (index) => setState(() => _onglet = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.groups),
            label: Lexique.ongletPasseurs,
          ),
          NavigationDestination(
            icon: Icon(Icons.route),
            label: Lexique.ongletRoutes,
          ),
        ],
      ),
    );
  }
}
