import 'dart:math';

import 'catalogue.dart';
import 'models/film.dart';
import 'models/salle.dart';
import 'models/seance.dart';

/// Le programme du ciné-club, calculé jour par jour.
///
/// Le programme d'un jour est tiré au hasard, mais avec une graine qui
/// dépend de la date : le même jour donne toujours le même programme, sans
/// rien stocker.
class Programme {
  /// Entre l'ouverture des portes et le début du film.
  static const accueil = 10;

  /// La dernière séance doit finir dans ce délai (en minutes).
  static const dureeMaxDerniereSeance = 240;

  final Catalogue catalogue;

  Programme(this.catalogue);

  /// Les séances du jour [date] (l'heure est ignorée), triées par heure.
  List<Seance> jour(DateTime date) {
    final random = Random(date.year * 10000 + date.month * 100 + date.day);
    final seances = <Seance>[];
    for (final salle in catalogue.salles) {
      for (var i = 0; i < salle.horaires.length; i++) {
        seances.add(_seance(date, salle, i, random));
      }
    }
    seances.sort((a, b) => a.debut.compareTo(b.debut));
    return seances;
  }

  /// La séance d'identifiant [id] (`20261005-1-2030`), ou `null`.
  Seance? parId(String id) {
    final m = RegExp(r'^(\d{4})(\d{2})(\d{2})-\d+-\d{4}$').firstMatch(id);
    if (m == null) return null;
    final date = DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
    for (final s in jour(date)) {
      if (s.id == id) return s;
    }
    return null;
  }

  Seance _seance(DateTime date, Salle salle, int i, Random random) {
    final h = salle.horaires[i];
    final debut = DateTime(date.year, date.month, date.day, h.heure, h.minute);

    // le temps disponible avant la séance suivante de la même salle
    final int place;
    if (i + 1 < salle.horaires.length) {
      final s = salle.horaires[i + 1];
      place = (s.heure * 60 + s.minute) - (h.heure * 60 + h.minute);
    } else {
      place = dureeMaxDerniereSeance;
    }

    final film = _auHasard(
      catalogue.longs.where((f) => accueil + f.duree <= place),
      random,
    )!;
    final premierePartie = _auHasard(
      catalogue.courts.where((f) => accueil + f.duree + film.duree <= place),
      random,
    );

    return Seance(
      id: '${_jj(date)}-${salle.id}-${_deux(h.heure)}${_deux(h.minute)}',
      debut: debut,
      salle: salle,
      film: film,
      premierePartie: premierePartie,
      piano: random.nextBool(),
    );
  }

  static Film? _auHasard(Iterable<Film> films, Random random) {
    final liste = films.toList();
    if (liste.isEmpty) return null;
    return liste[random.nextInt(liste.length)];
  }

  static String _deux(int n) => n.toString().padLeft(2, '0');
  static String _jj(DateTime d) => '${d.year}${_deux(d.month)}${_deux(d.day)}';
}
