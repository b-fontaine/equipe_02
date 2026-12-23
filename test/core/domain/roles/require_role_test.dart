// Tests de la garde RequireRole, dont le test de refus exigé pour chaque action protégée.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';

void main() {
  const reserveAuGreffier = RequireRole({Role.greffier});

  test('refuse l’accès à un passeur', () {
    final passeur = UtilisateurCourantSimule(role: Role.passeur);

    expect(reserveAuGreffier.autorise(passeur), isFalse);
    expect(
      () => reserveAuGreffier.verifier(passeur),
      throwsA(
        isA<AccesRefuse>().having((e) => e.role, 'rôle refusé', Role.passeur),
      ),
    );
  });

  test('autorise l’accès au greffier', () {
    final greffier = UtilisateurCourantSimule(role: Role.greffier);

    expect(reserveAuGreffier.autorise(greffier), isTrue);
    expect(() => reserveAuGreffier.verifier(greffier), returnsNormally);
  });

  group('verifierOuProprietaire', () {
    final passeur = UtilisateurCourantSimule(
      identifiant: 'pseudo-demo-1',
      role: Role.passeur,
    );

    test('autorise le propriétaire de la ressource', () {
      expect(
        () => reserveAuGreffier.verifierOuProprietaire(
          passeur,
          proprietaireId: 'pseudo-demo-1',
        ),
        returnsNormally,
      );
    });

    test('refuse un passeur qui n’est pas le propriétaire', () {
      expect(
        () => reserveAuGreffier.verifierOuProprietaire(
          passeur,
          proprietaireId: 'pseudo-demo-2',
        ),
        throwsA(
          isA<AccesRefuse>().having(
            (e) => e.proprietairePossible,
            'propriétaire accepté',
            isTrue,
          ),
        ),
      );
    });

    test('refuse un passeur quand la ressource n’a pas de propriétaire', () {
      expect(
        () => reserveAuGreffier.verifierOuProprietaire(
          passeur,
          proprietaireId: null,
        ),
        throwsA(isA<AccesRefuse>()),
      );
    });

    test('autorise le greffier, propriétaire ou non', () {
      final greffier = UtilisateurCourantSimule(role: Role.greffier);

      expect(
        () => reserveAuGreffier.verifierOuProprietaire(
          greffier,
          proprietaireId: null,
        ),
        returnsNormally,
      );
    });
  });
}
