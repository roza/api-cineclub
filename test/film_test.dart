import 'package:cineclub_api/cineclub_api.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('le catalogue contient 27 films, dont 7 longs', () {
    expect(catalogue.films, hasLength(27));
    expect(catalogue.longs, hasLength(7));
  });

  test('toJson puis fromJson redonne le même film', () {
    for (final f in catalogue.films) {
      expect(Film.fromJson(f.toJson()).toJson(), equals(f.toJson()));
    }
  });

  test('un film sans titre lève une FormatException', () {
    final json = catalogue.films.first.toJson()..remove('titre');
    expect(() => Film.fromJson(json), throwsFormatException);
  });

  test('un film peut ne pas avoir d\'affiche', () {
    final taris = catalogue.films.singleWhere(
      (f) => f.titre.startsWith('Taris'),
    );
    expect(taris.affiche, isNull);
    expect(taris.toResumeJson()['affiche'], isNull);
  });

  test('les genres sont triés et sans doublon', () {
    final genres = catalogue.genres;
    expect(genres, equals(genres.toSet().toList()..sort()));
    expect(genres, contains('fantastique'));
  });
}
