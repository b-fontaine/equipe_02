// Le résultat d'un jugement : ce que dit la règle, avant d'être daté et enregistré.
import 'package:equatable/equatable.dart';

import '../../../passeurs/domain/entities/passeur.dart';
import 'issue_traversee.dart';

class Jugement extends Equatable {
  const Jugement({
    required this.total,
    required this.issue,
    required this.soufflePerdu,
    required this.renomGagne,
    required this.passeurApres,
  });

  /// Éclat de la lune, plus aptitude de la voie, plus rang.
  final int total;
  final IssueTraversee issue;
  final int soufflePerdu;
  final int renomGagne;

  /// Le passeur tel qu'il est après la traversée (souffle, renom et rang à jour).
  final Passeur passeurApres;

  @override
  List<Object?> get props => [
    total,
    issue,
    soufflePerdu,
    renomGagne,
    passeurApres,
  ];
}
