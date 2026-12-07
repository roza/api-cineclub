import 'package:cineclub_api/cineclub_api.dart';
import 'package:test/test.dart';

void main() {
  test('normaliser enlève majuscules et accents', () {
    expect(normaliser('Fièvre'), equals('fievre'));
    expect(normaliser("L'Éclipse"), equals("l'eclipse"));
    expect(normaliser('Méliès'), equals('melies'));
  });

  test('normaliser laisse le reste intact', () {
    expect(normaliser('nosferatu 1922'), equals('nosferatu 1922'));
    expect(normaliser(''), isEmpty);
  });
}
