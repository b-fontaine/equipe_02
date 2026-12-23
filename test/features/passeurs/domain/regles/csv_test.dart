// Tests du découpage d'un fichier CSV : séparateur, guillemets, saut de ligne Windows, lignes vides.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/regles/csv.dart';

void main() {
  test('découpe les lignes et les champs séparés par des virgules', () {
    final lignes = decouperCsv('pseudonyme,voie\nCorbeau-gris,veneur\n');

    expect(lignes.map((l) => l.champs), [
      ['pseudonyme', 'voie'],
      ['Corbeau-gris', 'veneur'],
    ]);
  });

  test('numérote les lignes comme dans le fichier, lignes vides comprises', () {
    final lignes = decouperCsv(
      'pseudonyme,voie\n\nCorbeau-gris,veneur\n   \nBrume-07,pisteur',
    );

    expect(lignes.map((l) => l.numero), [1, 3, 5]);
  });

  test('accepte les fins de ligne Windows et le BOM', () {
    final lignes = decouperCsv(
      '\uFEFFpseudonyme,voie\r\nCorbeau-gris,veneur\r\n',
    );

    expect(lignes.map((l) => l.champs), [
      ['pseudonyme', 'voie'],
      ['Corbeau-gris', 'veneur'],
    ]);
  });

  test('reconnaît le point-virgule quand l’en-tête l’utilise', () {
    final lignes = decouperCsv('pseudonyme;voie\nCorbeau-gris;veneur');

    expect(lignes.last.champs, ['Corbeau-gris', 'veneur']);
  });

  test('retire les espaces autour des champs', () {
    final lignes = decouperCsv('pseudonyme , voie\n  Corbeau-gris , veneur ');

    expect(lignes.map((l) => l.champs), [
      ['pseudonyme', 'voie'],
      ['Corbeau-gris', 'veneur'],
    ]);
  });

  test('un champ entre guillemets peut contenir le séparateur et des guillemets doublés', () {
    final lignes = decouperCsv('pseudonyme,voie\n"Corbeau, ""gris""",veneur');

    expect(lignes.last.champs, ['Corbeau, "gris"', 'veneur']);
  });

  test('un contenu vide ne donne aucune ligne', () {
    expect(decouperCsv(''), isEmpty);
    expect(decouperCsv('  \n\n'), isEmpty);
  });
}
