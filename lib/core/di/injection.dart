// Annuaire get_it : seul endroit où l'on enregistre les pièces de l'application.
import 'package:get_it/get_it.dart';

import '../../features/demonstration/data/source_de_demonstration_graine.dart';
import '../../features/demonstration/domain/services/source_de_demonstration.dart';
import '../../features/demonstration/domain/usecases/charger_jeu_de_demonstration.dart';
import '../../features/demonstration/presentation/demonstration_cubit.dart';
import '../../features/passeurs/data/passeurs_repository_drift.dart';
import '../../features/passeurs/data/selecteur_de_fichier_picker.dart';
import '../../features/passeurs/domain/repositories/passeurs_repository.dart';
import '../../features/passeurs/domain/services/selecteur_de_fichier_csv.dart';
import '../../features/passeurs/domain/usecases/accorder_repos.dart';
import '../../features/passeurs/domain/usecases/importer_passeurs_csv.dart';
import '../../features/passeurs/domain/usecases/inscrire_passeur.dart';
import '../../features/passeurs/domain/usecases/lire_passeur.dart';
import '../../features/passeurs/domain/usecases/lire_passeurs.dart';
import '../../features/passeurs/domain/usecases/lire_passeurs_a_surveiller.dart';
import '../../features/passeurs/domain/usecases/modifier_passeur.dart';
import '../../features/passeurs/domain/usecases/supprimer_passeur.dart';
import '../../features/passeurs/presentation/fiche_passeur_cubit.dart';
import '../../features/passeurs/presentation/import_csv_cubit.dart';
import '../../features/passeurs/presentation/passeurs_cubit.dart';
import '../../features/passeurs/presentation/surveillance_cubit.dart';
import '../../features/routes_brume/data/routes_repository_drift.dart';
import '../../features/routes_brume/domain/repositories/routes_repository.dart';
import '../../features/routes_brume/domain/usecases/lire_routes.dart';
import '../../features/routes_brume/domain/usecases/ouvrir_route.dart';
import '../../features/routes_brume/presentation/routes_cubit.dart';
import '../../features/traversees/data/traversees_repository_drift.dart';
import '../../features/traversees/domain/repositories/traversees_repository.dart';
import '../../features/traversees/domain/usecases/juger_une_traversee.dart';
import '../../features/traversees/domain/usecases/lire_historique_passeur.dart';
import '../../features/traversees/domain/usecases/lire_traversees.dart';
import '../../features/traversees/presentation/historique_passeur_cubit.dart';
import '../../features/traversees/presentation/traversees_cubit.dart';
import '../data/base_de_donnees.dart';
import '../data/horloge_systeme.dart';
import '../domain/roles/utilisateur_courant.dart';
import '../domain/services/horloge.dart';
import '../presentation/role_cubit.dart';

final sl = GetIt.instance;

/// Enregistre toutes les pièces. Les tests peuvent fournir leur base, leur source de démonstration
/// et leur sélecteur de fichier CSV.
void configurerDependances({
  BaseDeDonnees? base,
  SourceDeDemonstration? source,
  SelecteurDeFichierCsv? selecteurCsv,
}) {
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
  sl.registerFactory<InscrirePasseur>(() => InscrirePasseur(sl(), sl()));
  sl.registerFactory<LirePasseur>(() => LirePasseur(sl()));
  sl.registerFactory<ModifierPasseur>(() => ModifierPasseur(sl(), sl()));
  sl.registerFactory<SupprimerPasseur>(() => SupprimerPasseur(sl(), sl()));
  sl.registerFactory<AccorderRepos>(() => AccorderRepos(sl(), sl()));
  sl.registerLazySingleton<SelecteurDeFichierCsv>(
    () => selecteurCsv ?? SelecteurDeFichierPicker(),
  );
  sl.registerFactory<ImporterPasseursCsv>(
    () => ImporterPasseursCsv(sl(), sl(), sl()),
  );
  sl.registerFactory<ImportCsvCubit>(
    () => ImportCsvCubit(importerPasseursCsv: sl()),
  );
  sl.registerFactory<LirePasseursASurveiller>(
    () => LirePasseursASurveiller(sl()),
  );
  sl.registerFactory<SurveillanceCubit>(
    () => SurveillanceCubit(lirePasseursASurveiller: sl()),
  );
  sl.registerFactory<PasseursCubit>(
    () => PasseursCubit(lirePasseurs: sl(), inscrirePasseur: sl()),
  );
  sl.registerFactoryParam<FichePasseurCubit, int, void>(
    (passeurId, _) => FichePasseurCubit(
      passeurId: passeurId,
      lirePasseur: sl(),
      modifierPasseur: sl(),
      supprimerPasseur: sl(),
      accorderRepos: sl(),
    ),
  );

  // Feature routes_brume : data, puis domain, puis presentation.
  sl.registerLazySingleton<RoutesRepository>(() => RoutesRepositoryDrift(sl()));
  sl.registerFactory<LireRoutes>(() => LireRoutes(sl()));
  sl.registerFactory<OuvrirRoute>(() => OuvrirRoute(sl(), sl()));
  sl.registerFactory<RoutesCubit>(
    () => RoutesCubit(lireRoutes: sl(), ouvrirRoute: sl()),
  );

  // Feature demonstration : data, puis domain, puis presentation.
  sl.registerLazySingleton<SourceDeDemonstration>(
    () => source ?? SourceDeDemonstrationGraine(),
  );
  sl.registerFactory<ChargerJeuDeDemonstration>(
    () => ChargerJeuDeDemonstration(
      passeurs: sl(),
      routes: sl(),
      traversees: sl(),
      utilisateur: sl(),
      source: sl(),
    ),
  );
  sl.registerFactory<DemonstrationCubit>(
    () => DemonstrationCubit(chargerJeuDeDemonstration: sl()),
  );

  // Feature traversees : data, puis domain, puis presentation.
  sl.registerLazySingleton<TraverseesRepository>(
    () => TraverseesRepositoryDrift(sl()),
  );
  sl.registerFactory<LireTraversees>(() => LireTraversees(sl()));
  sl.registerFactory<LireHistoriquePasseur>(() => LireHistoriquePasseur(sl()));
  sl.registerFactoryParam<HistoriquePasseurCubit, int, void>(
    (passeurId, _) => HistoriquePasseurCubit(
      passeurId: passeurId,
      lireHistoriquePasseur: sl(),
    ),
  );
  sl.registerFactory<JugerUneTraversee>(
    () => JugerUneTraversee(
      passeurs: sl(),
      routes: sl(),
      traversees: sl(),
      utilisateur: sl(),
      horloge: sl(),
    ),
  );
  sl.registerFactory<TraverseesCubit>(
    () => TraverseesCubit(
      lirePasseurs: sl(),
      lireRoutes: sl(),
      lireTraversees: sl(),
      jugerUneTraversee: sl(),
    ),
  );
}
