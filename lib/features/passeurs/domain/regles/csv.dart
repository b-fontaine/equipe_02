// Découpage d'un fichier CSV : séparateur « , » ou « ; », guillemets, lignes vides ignorées.
import 'package:equatable/equatable.dart';

/// Une ligne de données ; [numero] est son numéro dans le fichier (la première ligne vaut 1).
class LigneCsv extends Equatable {
  const LigneCsv({required this.numero, required this.champs});

  final int numero;
  final List<String> champs;

  @override
  List<Object?> get props => [numero, champs];
}

/// Découpe [contenu] en lignes et en champs. Les lignes vides sont ignorées, mais comptées.
/// Le séparateur est le point-virgule si la première ligne en contient plus que de virgules.
List<LigneCsv> decouperCsv(String contenu) {
  final sansBom = contenu.startsWith('\uFEFF') ? contenu.substring(1) : contenu;
  final lignes = sansBom
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');
  final premiere = lignes.firstWhere(
    (ligne) => ligne.trim().isNotEmpty,
    orElse: () => '',
  );
  final separateur =
      ';'.allMatches(premiere).length > ','.allMatches(premiere).length
      ? ';'
      : ',';
  return [
    for (final (index, ligne) in lignes.indexed)
      if (ligne.trim().isNotEmpty)
        LigneCsv(numero: index + 1, champs: _champs(ligne, separateur)),
  ];
}

List<String> _champs(String ligne, String separateur) {
  final champs = <String>[];
  final courant = StringBuffer();
  var entreGuillemets = false;
  for (var i = 0; i < ligne.length; i++) {
    final caractere = ligne[i];
    if (entreGuillemets) {
      if (caractere == '"') {
        if (i + 1 < ligne.length && ligne[i + 1] == '"') {
          courant.write('"');
          i++;
        } else {
          entreGuillemets = false;
        }
      } else {
        courant.write(caractere);
      }
    } else if (caractere == '"') {
      entreGuillemets = true;
    } else if (caractere == separateur) {
      champs.add(courant.toString().trim());
      courant.clear();
    } else {
      courant.write(caractere);
    }
  }
  champs.add(courant.toString().trim());
  return champs;
}
