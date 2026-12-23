// Fausses pièces partagées par les tests : elles remplacent l'heure et les repositories.
import 'package:projet_fil_rouge/core/domain/services/horloge.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/repositories/passeurs_repository.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/services/selecteur_de_fichier_csv.dart';
import 'package:projet_fil_rouge/features/demonstration/domain/entities/plan_de_demonstration.dart';
import 'package:projet_fil_rouge/features/demonstration/domain/services/source_de_demonstration.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/repositories/routes_repository.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/repositories/traversees_repository.dart';

/// Sélecteur de fichier CSV qui « choisit » un contenu fixé par le test (null : choix annulé).
class FausseSelecteurDeFichierCsv implements SelecteurDeFichierCsv {
  FausseSelecteurDeFichierCsv([this.contenu]);

  String? contenu;

  @override
  Future<String?> choisir() async => contenu;
}

/// Source de démonstration qui renvoie toujours le même petit plan.
class FausseSourceDeDemonstration implements SourceDeDemonstration {
  FausseSourceDeDemonstration(this.plan);

  final PlanDeDemonstration plan;

  @override
  PlanDeDemonstration creer() => plan;
}

/// Repository des traversées en mémoire : met aussi à jour le passeur, comme la version drift.
class FausseTraverseesRepository implements TraverseesRepository {
  FausseTraverseesRepository([this._passeurs]);

  final PasseursRepository? _passeurs;
  final List<Traversee> _traversees = [];
  int _prochainId = 1000;

  /// Les traversées actuellement enregistrées, dans l'ordre d'enregistrement.
  List<Traversee> get enregistrees => List.unmodifiable(_traversees);

  @override
  Future<Traversee> enregistrerJugement(
    Traversee traversee,
    Passeur passeurApres,
  ) async {
    final creee = traversee.copyWith(id: _prochainId++);
    _traversees.add(creee);
    await _passeurs?.mettreAJour(passeurApres);
    return creee;
  }

  @override
  Future<List<Traversee>> lireToutes() async => enregistrees.reversed.toList();

  @override
  Future<List<Traversee>> lireDuPasseur(int passeurId) async =>
      enregistrees.reversed.where((t) => t.passeurId == passeurId).toList();
}

/// Repository des routes en mémoire : même contrat que la version drift, sans base.
class FausseRoutesRepository implements RoutesRepository {
  FausseRoutesRepository([Iterable<RouteBrume> initiales = const []]) {
    for (final route in initiales) {
      _routes[route.id!] = route;
    }
  }

  final Map<int, RouteBrume> _routes = {};
  int _prochainId = 1000;

  /// Les routes actuellement enregistrées, dans l'ordre d'enregistrement.
  List<RouteBrume> get enregistrees => _routes.values.toList();

  @override
  Future<RouteBrume> ajouter(RouteBrume route) async {
    final creee = route.copyWith(id: _prochainId++);
    _routes[creee.id!] = creee;
    return creee;
  }

  @override
  Future<List<RouteBrume>> lireToutes() async => enregistrees;

  @override
  Future<RouteBrume?> lire(int id) async => _routes[id];
}

/// Horloge arrêtée sur un instant fixe.
class FausseHorloge implements Horloge {
  FausseHorloge(this.instant);

  DateTime instant;

  @override
  DateTime maintenant() => instant;
}

/// Repository des passeurs en mémoire : même contrat que la version drift, sans base.
class FaussePasseursRepository implements PasseursRepository {
  FaussePasseursRepository([Iterable<Passeur> initiaux = const []]) {
    for (final passeur in initiaux) {
      _passeurs[passeur.id!] = passeur;
    }
  }

  final Map<int, Passeur> _passeurs = {};
  int _prochainId = 1000;

  /// Les passeurs actuellement enregistrés, dans l'ordre d'enregistrement.
  List<Passeur> get enregistres => _passeurs.values.toList();

  @override
  Future<Passeur> ajouter(Passeur passeur) async {
    final cree = passeur.copyWith(id: _prochainId++);
    _passeurs[cree.id!] = cree;
    return cree;
  }

  @override
  Future<List<Passeur>> lireTous() async =>
      enregistres..sort((a, b) => a.pseudonyme.compareTo(b.pseudonyme));

  @override
  Future<bool> existePseudonyme(String pseudonyme) async =>
      _passeurs.values.any((p) => p.pseudonyme == pseudonyme);

  @override
  Future<Passeur?> lire(int id) async => _passeurs[id];

  @override
  Future<void> mettreAJour(Passeur passeur) async {
    _passeurs[passeur.id!] = passeur;
  }

  @override
  Future<void> supprimer(int id) async {
    _passeurs.remove(id);
  }
}
