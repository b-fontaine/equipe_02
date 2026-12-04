// Entité métier représentant une traversée jugée et l'état du passeur après jugement.
import 'package:equatable/equatable.dart';

import 'issue_traversee.dart';
import 'passeur.dart';
import 'route_brume.dart';

class Traversee extends Equatable {
  const Traversee({
    required this.passeur,
    required this.passeurApres,
    required this.route,
    required this.eclat,
    required this.total,
    required this.issue,
    required this.soufflePerdu,
    required this.renomGagne,
    required this.rangAvant,
    required this.rangApres,
  });

  final Passeur passeur;
  final Passeur passeurApres;
  final RouteBrume route;
  final int eclat;
  final int total;
  final IssueTraversee issue;
  final int soufflePerdu;
  final int renomGagne;
  final int rangAvant;
  final int rangApres;

  @override
  List<Object?> get props => [
    passeur,
    passeurApres,
    route,
    eclat,
    total,
    issue,
    soufflePerdu,
    renomGagne,
    rangAvant,
    rangApres,
  ];
}
