// Une route ouverte par le greffe : nature du péril, péril, usure et renom promis.
import 'package:equatable/equatable.dart';

import 'nature_peril.dart';

class RouteBrume extends Equatable {
  const RouteBrume({
    this.id,
    required this.nature,
    required this.peril,
    required this.usure,
    required this.renomPromis,
  });

  /// Absent tant que la route n'est pas enregistrée.
  final int? id;
  final NaturePeril nature;

  /// Total à atteindre pour tenir le passage.
  final int peril;

  /// Souffle perdu quand le passage est rompu.
  final int usure;

  /// Renom gagné quand le passage est tenu.
  final int renomPromis;

  RouteBrume copyWith({
    int? id,
    NaturePeril? nature,
    int? peril,
    int? usure,
    int? renomPromis,
  }) => RouteBrume(
    id: id ?? this.id,
    nature: nature ?? this.nature,
    peril: peril ?? this.peril,
    usure: usure ?? this.usure,
    renomPromis: renomPromis ?? this.renomPromis,
  );

  @override
  List<Object?> get props => [id, nature, peril, usure, renomPromis];
}
