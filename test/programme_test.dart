import 'package:cineclub_api/cineclub_api.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  final programme = Programme(catalogue);
  final lundi = DateTime(2026, 10, 5);

  test('six séances par jour, triées par heure', () {
    final seances = programme.jour(lundi);
    expect(seances, hasLength(6));
    for (var i = 1; i < seances.length; i++) {
      expect(seances[i].debut.isBefore(seances[i - 1].debut), isFalse);
    }
  });

  test('le même jour donne toujours le même programme', () {
    final a = programme.jour(lundi).map((s) => s.toJson()).toList();
    final b = programme.jour(lundi).map((s) => s.toJson()).toList();
    expect(a, equals(b));
  });

  test('deux jours différents donnent des programmes différents', () {
    final films = [
      for (var j = 0; j < 7; j++)
        programme
            .jour(lundi.add(Duration(days: j)))
            .map((s) => s.film.id)
            .join(','),
    ];
    expect(films.toSet().length, greaterThan(1));
  });

  test('un long en séance, un court en première partie', () {
    for (var j = 0; j < 14; j++) {
      for (final s in programme.jour(lundi.add(Duration(days: j)))) {
        expect(s.film.estCourt, isFalse);
        expect(s.premierePartie?.estCourt ?? true, isTrue);
      }
    }
  });

  test('une séance finit avant la suivante dans la même salle', () {
    for (var j = 0; j < 14; j++) {
      final seances = programme.jour(lundi.add(Duration(days: j)));
      for (final salle in catalogue.salles) {
        final s = seances.where((s) => s.salle.id == salle.id).toList();
        for (var i = 0; i + 1 < s.length; i++) {
          final duree =
              Programme.accueil +
              (s[i].premierePartie?.duree ?? 0) +
              s[i].film.duree;
          final fin = s[i].debut.add(Duration(minutes: duree));
          expect(fin.isAfter(s[i + 1].debut), isFalse, reason: s[i].id);
        }
      }
    }
  });

  test('parId retrouve chaque séance', () {
    for (final s in programme.jour(lundi)) {
      expect(programme.parId(s.id)?.toJson(), equals(s.toJson()));
    }
    expect(programme.parId('20261005-1-0900'), isNull);
    expect(programme.parId('n-importe-quoi'), isNull);
  });

  test('debut au format ISO, sans fuseau', () {
    final s = programme.jour(lundi).first;
    expect(s.debutIso, equals('2026-10-05T14:00'));
    expect(DateTime.parse(s.debutIso), equals(s.debut));
  });
}
