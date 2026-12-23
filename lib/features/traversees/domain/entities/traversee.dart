// Une traversée jugée : ce que le registre garde, pour expliquer le rang et le souffle d'un passeur.
import 'package:equatable/equatable.dart';

import 'issue_traversee.dart';

class Traversee extends Equatable {
  const Traversee({
    this.id,
    required this.passeurId,
    required this.routeId,
    required this.eclat,
    required this.total,
    required this.issue,
    required this.soufflePerdu,
    required this.renomGagne,
    required this.rangAvant,
    required this.rangApres,
    required this.jugeLe,
  });

  /// Absent tant que la traversée n'est pas enregistrée.
  final int? id;
  final int passeurId;
  final int routeId;
  final int eclat;
  final int total;
  final IssueTraversee issue;
  final int soufflePerdu;
  final int renomGagne;
  final int rangAvant;
  final int rangApres;

  /// Instant du jugement, en UTC.
  final DateTime jugeLe;

  Traversee copyWith({int? id, int? passeurId, IssueTraversee? issue}) =>
      Traversee(
        id: id ?? this.id,
        passeurId: passeurId ?? this.passeurId,
        routeId: routeId,
        eclat: eclat,
        total: total,
        issue: issue ?? this.issue,
        soufflePerdu: soufflePerdu,
        renomGagne: renomGagne,
        rangAvant: rangAvant,
        rangApres: rangApres,
        jugeLe: jugeLe,
      );

  @override
  List<Object?> get props => [
    id,
    passeurId,
    routeId,
    eclat,
    total,
    issue,
    soufflePerdu,
    renomGagne,
    rangAvant,
    rangApres,
    jugeLe,
  ];
}
