// États de l'écran du registre : ce que la page doit afficher à chaque instant.
import 'package:equatable/equatable.dart';

import '../domain/entities/passeur.dart';

sealed class PasseursState extends Equatable {
  const PasseursState();

  @override
  List<Object?> get props => [];
}

/// Les passeurs sont en cours de lecture.
final class PasseursChargement extends PasseursState {
  const PasseursChargement();
}

/// L'écran est prêt : la liste des passeurs et un éventuel message d'alerte.
final class PasseursPret extends PasseursState {
  const PasseursPret({required this.passeurs, this.alerte});

  final List<Passeur> passeurs;
  final String? alerte;

  @override
  List<Object?> get props => [passeurs, alerte];
}

/// Une erreur inattendue empêche d'afficher l'écran.
final class PasseursErreur extends PasseursState {
  const PasseursErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
