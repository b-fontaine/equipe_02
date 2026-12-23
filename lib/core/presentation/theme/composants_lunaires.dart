import 'package:material_ui/material_ui.dart';

import 'theme_lunaire.dart';

class CarteLunaire extends StatelessWidget {
  const CarteLunaire({
    super.key,
    required this.child,
    this.bordureDoree = false,
  });

  final Widget child;
  final bool bordureDoree;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [ThemeLunaire.surfaceElevee, Color(0xff0f1320)],
      ),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: bordureDoree
            ? ThemeLunaire.orLunaire.withValues(alpha: 0.34)
            : Colors.white.withValues(alpha: 0.1),
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x59000000),
          blurRadius: 30,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: child,
  );
}

enum TonStatut { ok, danger, avertissement }

class PastilleDeStatut extends StatelessWidget {
  const PastilleDeStatut({
    super.key,
    required this.texte,
    this.ton = TonStatut.ok,
  });

  final String texte;
  final TonStatut ton;

  @override
  Widget build(BuildContext context) {
    final couleur = switch (ton) {
      TonStatut.ok => ThemeLunaire.sarcelle,
      TonStatut.danger => ThemeLunaire.cramoisi,
      TonStatut.avertissement => ThemeLunaire.ambre,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: couleur.withValues(alpha: 0.4)),
      ),
      child: Text(
        texte,
        style: TextStyle(color: couleur, fontWeight: FontWeight.w600),
      ),
    );
  }
}

enum EtatJauge { vide, basse, normale }

class JaugeLunaire extends StatelessWidget {
  const JaugeLunaire({
    super.key,
    required this.titre,
    required this.valeur,
    required this.progression,
    this.sousTitre,
    this.couleur = ThemeLunaire.sarcelle,
  });

  final String titre;
  final String valeur;
  final String? sousTitre;
  final double progression;
  final Color couleur;

  static EtatJauge etatPour(double progression) => progression <= 0
      ? EtatJauge.vide
      : progression <= 0.25
      ? EtatJauge.basse
      : EtatJauge.normale;

  @override
  Widget build(BuildContext context) => Semantics(
    key: const Key('jauge_semantique'),
    label: titre,
    value: valeur,
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titre, style: Theme.of(context).textTheme.titleMedium),
                    if (sousTitre != null)
                      Text(
                        sousTitre!,
                        style: const TextStyle(
                          color: ThemeLunaire.texteAttenue,
                        ),
                      ),
                  ],
                ),
              ),
              Text(valeur, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              height: 9,
              color: ThemeLunaire.fondProfond,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                key: const Key('jauge_remplissage'),
                widthFactor: progression.clamp(0.0, 1.0),
                child: ColoredBox(color: couleur),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class InsigneLune extends StatelessWidget {
  const InsigneLune({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: Icon(
      Icons.nights_stay_outlined,
      color: ThemeLunaire.orLunaire,
      size: 32,
    ),
  );
}

class MedaillonLunaire extends StatelessWidget {
  const MedaillonLunaire({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            ThemeLunaire.orLunaire.withValues(alpha: 0.25),
            ThemeLunaire.surface,
          ],
        ),
        border: Border.all(
          color: ThemeLunaire.orLunaire.withValues(alpha: 0.5),
        ),
      ),
      child: const Icon(
        Icons.nights_stay,
        color: ThemeLunaire.orLunaire,
        size: 42,
      ),
    ),
  );
}
