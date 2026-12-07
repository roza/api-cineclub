import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('films', () {
    test('première page : 20 films, et le total', () async {
      final r = await envoyer('/api/v1/films');
      expect(r.statusCode, equals(200));
      expect(r.headers['content-type'], contains('charset=utf-8'));
      final data = await corps(r);
      expect(data['total'], equals(27));
      expect(data['results'], hasLength(20));
    });

    test('page 2 : la suite', () async {
      final data = await corps(await envoyer('/api/v1/films?page=2'));
      expect(data['results'], hasLength(7));
    });

    test('recherche sans accents, dans le titre et la réalisation', () async {
      final fievre = await corps(await envoyer('/api/v1/films?q=fievre'));
      expect(fievre['results'].single['titre'], equals('Fièvre'));
      final melies = await corps(await envoyer('/api/v1/films?q=melies'));
      expect(melies['total'], greaterThan(5));
    });

    test('filtre par genre', () async {
      final data = await corps(await envoyer('/api/v1/films?genre=animation'));
      expect(data['results'].single['titre'], equals('Fantasmagorie'));
    });

    test('paramètres incorrects : 400', () async {
      for (final q in ['page=0', 'page=abc', 'limite=0', 'limite=51']) {
        final r = await envoyer('/api/v1/films?$q');
        expect(r.statusCode, equals(400), reason: q);
        expect((await corps(r))['status'], equals(400));
      }
    });

    test('un film par son identifiant', () async {
      final data = await corps(await envoyer('/api/v1/films/5'));
      expect(data['titre'], equals('Nosferatu le vampire'));
      expect(data['affiche']['licence'], isNotEmpty);
    });

    test('film inconnu : 404 ; identifiant incorrect : 400', () async {
      expect((await envoyer('/api/v1/films/999')).statusCode, equals(404));
      expect((await envoyer('/api/v1/films/abc')).statusCode, equals(400));
    });
  });

  group('séances', () {
    test("sans date : celles d'aujourd'hui", () async {
      final data = await corps(await envoyer('/api/v1/seances'));
      expect(data['date'], equals('2026-10-05'));
      expect(data['results'], hasLength(6));
      expect(data['results'].first['debut'], startsWith('2026-10-05T'));
    });

    test('une date du programme', () async {
      final data = await corps(
        await envoyer('/api/v1/seances?date=2026-10-18'),
      );
      expect(data['results'], hasLength(6));
    });

    test('date hors du programme, ou incorrecte : 400', () async {
      for (final d in ['2026-10-04', '2026-10-19', '2026-02-30', '5/10/2026']) {
        final r = await envoyer('/api/v1/seances?date=$d');
        expect(r.statusCode, equals(400), reason: d);
      }
    });

    test('filtre par film (long ou première partie)', () async {
      final tout = await corps(await envoyer('/api/v1/seances'));
      final id = tout['results'].first['film']['id'];
      final data = await corps(await envoyer('/api/v1/seances?film=$id'));
      expect(data['results'], isNotEmpty);
      for (final s in data['results']) {
        expect([s['film']['id'], s['premiere_partie']?['id']], contains(id));
      }
    });

    test('une séance par son identifiant', () async {
      final tout = await corps(await envoyer('/api/v1/seances'));
      final id = tout['results'].first['id'];
      final data = await corps(await envoyer('/api/v1/seances/$id'));
      expect(data, equals(tout['results'].first));
      expect(data['salle']['places'], greaterThan(0));
    });

    test('séance inconnue : 404', () async {
      final r = await envoyer('/api/v1/seances/20261005-1-0900');
      expect(r.statusCode, equals(404));
    });
  });

  test('salles, genres et tarifs (en centimes)', () async {
    expect(await corps(await envoyer('/api/v1/salles')), hasLength(2));
    expect(await corps(await envoyer('/api/v1/genres')), contains('drame'));
    final tarifs = await corps(await envoyer('/api/v1/tarifs'));
    expect(
      tarifs.first,
      equals({'code': 'plein', 'libelle': 'Plein tarif', 'prix_centimes': 800}),
    );
  });

  group('HTTP', () {
    test('en-tête CORS sur toutes les réponses, même les erreurs', () async {
      for (final chemin in ['/api/v1/films', '/api/v1/films/999']) {
        final r = await envoyer(chemin);
        expect(r.headers['access-control-allow-origin'], equals('*'));
      }
    });

    test('OPTIONS (pré-vérification du navigateur) : 204', () async {
      final r = await envoyer('/api/v1/films', methode: 'OPTIONS');
      expect(r.statusCode, equals(204));
    });

    test('POST : 405, l\'API est en lecture seule', () async {
      final r = await envoyer('/api/v1/films', methode: 'POST');
      expect(r.statusCode, equals(405));
    });

    test('adresse inconnue : 404 en JSON', () async {
      final r = await envoyer('/api/v2/films');
      expect(r.statusCode, equals(404));
      expect((await corps(r))['message'], contains('/api/v2/films'));
    });
  });

  group('pannes simulées', () {
    test('panne=500', () async {
      final r = await envoyer('/api/v1/films?panne=500');
      expect(r.statusCode, equals(500));
    });

    test('panne=json : un corps illisible', () async {
      final r = await envoyer('/api/v1/films?panne=json');
      expect(r.statusCode, equals(200));
      expect(() async => corps(r), throwsFormatException);
    });

    test('panne=lent : la réponse arrive en retard', () async {
      final chrono = Stopwatch()..start();
      final r = await envoyer('/api/v1/films?panne=lent');
      expect(r.statusCode, equals(200));
      expect(chrono.elapsedMilliseconds, greaterThanOrEqualTo(50));
    });
  });
}
