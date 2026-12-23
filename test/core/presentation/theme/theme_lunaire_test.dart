// Tests du thème lunaire : palette sombre, police des titres et contrastes lisibles (WCAG AA).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/core/presentation/theme/theme_lunaire.dart';

/// Rapport de contraste WCAG entre deux couleurs opaques.
double contraste(Color a, Color b) {
  final clair = max(a.computeLuminance(), b.computeLuminance());
  final sombre = min(a.computeLuminance(), b.computeLuminance());
  return (clair + 0.05) / (sombre + 0.05);
}

void main() {
  final theme = ThemeLunaire.sombre();

  test('le thème est sombre, or lunaire sur fond profond', () {
    expect(theme.colorScheme.brightness, Brightness.dark);
    expect(theme.colorScheme.primary, ThemeLunaire.orLunaire);
    expect(theme.colorScheme.secondary, ThemeLunaire.sarcelle);
    expect(theme.colorScheme.error, ThemeLunaire.cramoisi);
    expect(theme.scaffoldBackgroundColor, ThemeLunaire.fondProfond);
  });

  test('les titres utilisent la police Cinzel', () {
    expect(ThemeLunaire.policeTitre, 'Cinzel');
    expect(theme.textTheme.headlineSmall?.fontFamily, 'Cinzel');
    expect(theme.textTheme.titleLarge?.fontFamily, 'Cinzel');
  });

  group('contrastes d’au moins 4,5 : 1', () {
    final textes = {
      'texte': ThemeLunaire.texte,
      'texte atténué': ThemeLunaire.texteAttenue,
      'or lunaire': ThemeLunaire.orLunaire,
      'sarcelle': ThemeLunaire.sarcelle,
      'cramoisi': ThemeLunaire.cramoisi,
      'ambre': ThemeLunaire.ambre,
    };
    final fonds = {
      'fond profond': ThemeLunaire.fondProfond,
      'surface': ThemeLunaire.surface,
      'surface élevée': ThemeLunaire.surfaceElevee,
    };
    for (final MapEntry(key: nomTexte, value: couleurTexte) in textes.entries) {
      for (final MapEntry(key: nomFond, value: couleurFond) in fonds.entries) {
        test('$nomTexte sur $nomFond', () {
          expect(
            contraste(couleurTexte, couleurFond),
            greaterThanOrEqualTo(4.5),
          );
        });
      }
    }

    test('le texte sombre des boutons or est lisible sur l’or', () {
      expect(
        contraste(ThemeLunaire.surTexteOr, ThemeLunaire.orLunaire),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  test('les cartes ont des coins arrondis de 16', () {
    final forme = theme.cardTheme.shape as RoundedRectangleBorder;

    expect(forme.borderRadius, BorderRadius.circular(16));
  });
}
