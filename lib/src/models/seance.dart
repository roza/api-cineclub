import 'film.dart';
import 'salle.dart';

/// Une séance : un long métrage, précédé éventuellement d'un court.
class Seance {
  final String id;

  /// Heure de Paris, sans fuseau.
  final DateTime debut;
  final Salle salle;
  final Film film;
  final Film? premierePartie;

  /// Film muet accompagné au piano, en direct.
  final bool piano;

  const Seance({
    required this.id,
    required this.debut,
    required this.salle,
    required this.film,
    required this.premierePartie,
    required this.piano,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'debut': debutIso,
    'salle': salle.toJson(),
    'film': film.toResumeJson(),
    'premiere_partie': premierePartie?.toResumeJson(),
    'piano': piano,
  };

  /// `2026-10-05T20:30` : lisible directement par `DateTime.parse`.
  String get debutIso => debut.toIso8601String().substring(0, 16);
}
