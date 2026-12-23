// L'issue d'une traversée : passage tenu ou rompu, dont les deux lunes franches.

enum IssueTraversee {
  tenue('tenue'),
  rompue('rompue'),

  /// Éclat de 20 : le passage est tenu quel que soit le total.
  tenuePleineLune('tenue_pleine_lune'),

  /// Éclat de 1 : le passage est rompu quel que soit le total.
  rompueLuneNoire('rompue_lune_noire');

  const IssueTraversee(this.code);

  /// Code stable, enregistré dans la base et utilisé dans les scénarios.
  final String code;

  /// L'issue portant ce code, ou null si le code est inconnu.
  static IssueTraversee? depuisCode(String code) {
    for (final issue in values) {
      if (issue.code == code) return issue;
    }
    return null;
  }

  bool get estTenue => this == tenue || this == tenuePleineLune;
}
