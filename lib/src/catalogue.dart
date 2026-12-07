import 'dart:convert';
import 'dart:io';

import 'models/film.dart';
import 'models/salle.dart';

/// Les films et les salles du ciné-club.
class Catalogue {
  final List<Film> films;
  final List<Salle> salles;

  Catalogue(this.films, {this.salles = sallesDuCineClub});

  /// Lit les films d'un fichier JSON (une liste de films).
  factory Catalogue.depuisFichier(String chemin) {
    final data = jsonDecode(File(chemin).readAsStringSync());
    if (data is! List) {
      throw FormatException('$chemin ne contient pas une liste de films');
    }
    return Catalogue([
      for (final f in data) Film.fromJson(f as Map<String, dynamic>),
    ]);
  }

  Iterable<Film> get longs => films.where((f) => !f.estCourt);
  Iterable<Film> get courts => films.where((f) => f.estCourt);

  Film? film(int id) {
    for (final f in films) {
      if (f.id == id) return f;
    }
    return null;
  }

  /// Tous les genres, sans doublon, triés.
  List<String> get genres =>
      {for (final f in films) ...f.genres}.toList()..sort();
}

const sallesDuCineClub = [
  Salle(
    id: 1,
    nom: 'Salle Méliès',
    places: 90,
    horaires: [
      (heure: 14, minute: 0),
      (heure: 17, minute: 30),
      (heure: 20, minute: 30),
    ],
  ),
  Salle(
    id: 2,
    nom: 'Salle Alice-Guy',
    places: 45,
    horaires: [
      (heure: 15, minute: 0),
      (heure: 18, minute: 30),
      (heure: 21, minute: 0),
    ],
  ),
];
