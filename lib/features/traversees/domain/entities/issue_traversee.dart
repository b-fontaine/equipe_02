// L'issue d'une traversée : passage tenu ou rompu.

enum IssueTraversee {
  tenue('tenue'),
  rompue('rompue');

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

  bool get estTenue => this == tenue;
}
