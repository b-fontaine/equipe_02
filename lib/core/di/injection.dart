// Annuaire get_it : seul endroit où l'on enregistre les pièces de l'application.
import 'package:get_it/get_it.dart';

import '../../features/passeurs/data/passeurs_repository_drift.dart';
import '../../features/passeurs/domain/repositories/passeurs_repository.dart';
import '../../features/passeurs/domain/usecases/inscrire_passeur.dart';
import '../../features/passeurs/domain/usecases/lire_passeurs.dart';
import '../../features/passeurs/presentation/passeurs_cubit.dart';
import '../data/base_de_donnees.dart';
import '../data/horloge_systeme.dart';
import '../domain/roles/utilisateur_courant.dart';
import '../domain/services/horloge.dart';
import '../presentation/role_cubit.dart';

final sl = GetIt.instance;

/// Enregistre toutes les pièces. Les tests peuvent fournir leur base.
void configurerDependances({BaseDeDonnees? base}) {
  // Commun : base de données, horloge et utilisateur courant simulé.
  sl.registerLazySingleton<BaseDeDonnees>(
    () => base ?? BaseDeDonnees(),
    dispose: (b) => b.close(),
  );
  sl.registerLazySingleton<Horloge>(HorlogeSysteme.new);
  sl.registerLazySingleton<UtilisateurCourantSimule>(
    UtilisateurCourantSimule.new,
  );
  // Le même objet, vu sous son contrat : le domaine ne connaît que UtilisateurCourant.
  sl.registerLazySingleton<UtilisateurCourant>(
    sl.get<UtilisateurCourantSimule>,
  );
  sl.registerFactory<RoleCubit>(() => RoleCubit(sl()));

  // Feature passeurs : data, puis domain, puis presentation.
  sl.registerLazySingleton<PasseursRepository>(
    () => PasseursRepositoryDrift(sl()),
  );
  sl.registerFactory<LirePasseurs>(() => LirePasseurs(sl()));
  sl.registerFactory<InscrirePasseur>(() => InscrirePasseur(sl()));
  sl.registerFactory<PasseursCubit>(
    () => PasseursCubit(lirePasseurs: sl(), inscrirePasseur: sl()),
  );
}
