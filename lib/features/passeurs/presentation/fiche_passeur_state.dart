// États de l'écran de la fiche d'un passeur.
import 'package:equatable/equatable.dart';

import '../domain/entities/passeur.dart';

sealed class FichePasseurState extends Equatable {
  const FichePasseurState();

  @override
  List<Object?> get props => [];
}

/// La fiche est en cours de lecture.
final class FicheChargement extends FichePasseurState {
  const FicheChargement();
}

/// La fiche est affichée, avec un éventuel message d'alerte.
final class FichePrete extends FichePasseurState {
  const FichePrete({required this.passeur, this.alerte});

  final Passeur passeur;
  final String? alerte;

  @override
  List<Object?> get props => [passeur, alerte];
}

/// La fiche vient d'être supprimée : l'écran se ferme.
final class FicheSupprimee extends FichePasseurState {
  const FicheSupprimee();
}

/// La fiche ne peut pas être affichée.
final class FicheErreur extends FichePasseurState {
  const FicheErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
