// Tests des composants lunaires : carte, pastille de statut, jauge, médaillon.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/core/presentation/theme/composants_lunaires.dart';
import 'package:projet_fil_rouge/core/presentation/theme/theme_lunaire.dart';

Widget habiller(Widget enfant) => MaterialApp(
  theme: ThemeLunaire.sombre(),
  home: Scaffold(body: Center(child: enfant)),
);

void main() {
  group('JaugeLunaire.etatPour', () {
    test('vide à 0', () => expect(JaugeLunaire.etatPour(0), EtatJauge.vide));
    test('basse jusqu’à 25 %', () {
      expect(JaugeLunaire.etatPour(0.25), EtatJauge.basse);
      expect(JaugeLunaire.etatPour(0.01), EtatJauge.basse);
    });
    test('normale au-dessus de 25 %', () {
      expect(JaugeLunaire.etatPour(0.26), EtatJauge.normale);
      expect(JaugeLunaire.etatPour(1), EtatJauge.normale);
    });
  });

  testWidgets('la jauge montre son titre, son sous-titre et sa valeur', (
    tester,
  ) async {
    await tester.pumpWidget(
      habiller(
        const JaugeLunaire(
          titre: 'Souffle',
          sousTitre: 'Points d’endurance',
          valeur: '30 / 30',
          progression: 1,
        ),
      ),
    );

    expect(find.text('Souffle'), findsOneWidget);
    expect(find.text('Points d’endurance'), findsOneWidget);
    expect(find.text('30 / 30'), findsOneWidget);
  });

  testWidgets('le remplissage suit la progression', (tester) async {
    await tester.pumpWidget(
      habiller(
        const JaugeLunaire(titre: 'Renom', valeur: '50', progression: 0.5),
      ),
    );

    final remplissage = tester.widget<FractionallySizedBox>(
      find.byKey(const Key('jauge_remplissage')),
    );
    expect(remplissage.widthFactor, 0.5);
  });

  testWidgets('une progression hors de 0 à 1 est ramenée dans l’intervalle', (
    tester,
  ) async {
    await tester.pumpWidget(
      habiller(
        const JaugeLunaire(titre: 'Renom', valeur: '9', progression: 1.7),
      ),
    );

    final remplissage = tester.widget<FractionallySizedBox>(
      find.byKey(const Key('jauge_remplissage')),
    );
    expect(remplissage.widthFactor, 1);
  });

  testWidgets('la jauge annonce sa valeur aux lecteurs d’écran', (
    tester,
  ) async {
    final poignee = tester.ensureSemantics();
    await tester.pumpWidget(
      habiller(
        const JaugeLunaire(
          titre: 'Souffle',
          valeur: '12 / 30',
          progression: 0.4,
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byKey(const Key('jauge_semantique'))),
      matchesSemantics(label: 'Souffle', value: '12 / 30'),
    );
    poignee.dispose();
  });

  testWidgets('la pastille de statut affiche son texte', (tester) async {
    await tester.pumpWidget(
      habiller(const PastilleDeStatut(texte: 'Prêt à partir')),
    );

    expect(find.text('Prêt à partir'), findsOneWidget);
  });

  testWidgets('les tons de la pastille changent sa couleur de texte', (
    tester,
  ) async {
    await tester.pumpWidget(
      habiller(
        const Column(
          children: [
            PastilleDeStatut(texte: 'Prêt', ton: TonStatut.ok),
            PastilleDeStatut(texte: 'Épuisé', ton: TonStatut.danger),
          ],
        ),
      ),
    );

    Color? couleur(String texte) =>
        tester.widget<Text>(find.text(texte)).style?.color;
    expect(couleur('Prêt'), ThemeLunaire.sarcelle);
    expect(couleur('Épuisé'), ThemeLunaire.cramoisi);
  });

  testWidgets('la carte affiche son contenu', (tester) async {
    await tester.pumpWidget(
      habiller(const CarteLunaire(child: Text('Contenu'))),
    );

    expect(find.text('Contenu'), findsOneWidget);
  });

  testWidgets('le médaillon et l’insigne sont décoratifs', (tester) async {
    await tester.pumpWidget(
      habiller(const Row(children: [MedaillonLunaire(), InsigneLune()])),
    );

    expect(find.byType(MedaillonLunaire), findsOneWidget);
    expect(find.byType(InsigneLune), findsOneWidget);
    expect(find.byType(ExcludeSemantics), findsWidgets);
  });
}
