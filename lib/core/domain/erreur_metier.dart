// Erreur métier : un refus attendu (donnée invalide, règle non respectée), avec un code stable.

class ErreurMetier implements Exception {
  const ErreurMetier({required this.code, required this.message});

  /// Code stable, en ASCII snake_case (ex. : `pseudonyme_invalide`), testable.
  final String code;

  /// Phrase affichable à l'utilisateur.
  final String message;

  @override
  String toString() => message;
}
