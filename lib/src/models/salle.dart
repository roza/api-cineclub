/// Une salle du ciné-club.
class Salle {
  final int id;
  final String nom;
  final int places;

  /// Les heures de début des séances, chaque jour, dans l'ordre.
  final List<({int heure, int minute})> horaires;

  const Salle({
    required this.id,
    required this.nom,
    required this.places,
    required this.horaires,
  });

  Map<String, dynamic> toJson() => {'id': id, 'nom': nom, 'places': places};
}
