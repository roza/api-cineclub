import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'catalogue.dart';
import 'models/tarif.dart';
import 'programme.dart';
import 'texte.dart';

/// L'API du ciné-club.
///
/// Toutes les réponses sont en JSON. Une erreur a un vrai code HTTP (400,
/// 404...) et un corps `{"status": 404, "message": "..."}`.
class CineClubApi {
  /// Nombre de jours du programme, à partir d'aujourd'hui.
  static const joursDeProgramme = 14;

  /// Nombre maximal de films par page.
  static const limiteMax = 50;

  final Catalogue catalogue;
  final Programme programme;

  /// L'heure qu'il est : `DateTime.now` en vrai, une heure fixe en test.
  final DateTime Function() now;

  /// Le délai de la panne `?panne=lent`.
  final Duration delaiPanne;

  CineClubApi(
    this.catalogue, {
    required this.now,
    this.delaiPanne = const Duration(seconds: 3),
  }) : programme = Programme(catalogue);

  /// Le serveur complet : les routes, entourées des middlewares.
  Handler get handler => const Pipeline()
      .addMiddleware(_cors)
      .addMiddleware(_getSeulement)
      .addMiddleware(_pannes)
      .addHandler(_routes().call);

  Router _routes() => Router(notFoundHandler: _inconnue)
    ..get('/api/v1/films', _films)
    ..get('/api/v1/films/<id>', _film)
    ..get('/api/v1/genres', (Request r) => _json(catalogue.genres))
    ..get('/api/v1/salles', (Request r) => _json(catalogue.salles))
    ..get('/api/v1/seances', _seances)
    ..get('/api/v1/seances/<id>', _seance)
    ..get('/api/v1/tarifs', (Request r) => _json(Tarif.values))
    ..get('/', _accueil);

  // --- les routes -------------------------------------------------------

  Response _films(Request request) {
    final params = request.url.queryParameters;
    final page = int.tryParse(params['page'] ?? '1');
    final limite = int.tryParse(params['limite'] ?? '20');
    if (page == null || page < 1) {
      return _erreur(400, 'page doit être un entier supérieur ou égal à 1');
    }
    if (limite == null || limite < 1 || limite > limiteMax) {
      return _erreur(400, 'limite doit être un entier entre 1 et $limiteMax');
    }

    var films = catalogue.films;
    final q = params['q'];
    if (q != null && q.isNotEmpty) {
      final cherche = normaliser(q);
      films = films
          .where(
            (f) =>
                normaliser(f.titre).contains(cherche) ||
                f.realisation.any((r) => normaliser(r).contains(cherche)),
          )
          .toList();
    }
    final genre = params['genre'];
    if (genre != null && genre.isNotEmpty) {
      films = films.where((f) => f.genres.contains(genre)).toList();
    }

    final debut = (page - 1) * limite;
    return _json({
      'total': films.length,
      'page': page,
      'limite': limite,
      'results': films.skip(debut).take(limite).toList(),
    });
  }

  Response _film(Request request, String id) {
    final n = int.tryParse(id);
    if (n == null) return _erreur(400, 'identifiant de film incorrect : $id');
    final film = catalogue.film(n);
    if (film == null) return _erreur(404, 'aucun film d\'identifiant $id');
    return _json(film);
  }

  Response _seances(Request request) {
    final params = request.url.queryParameters;
    final aujourdhui = _jour(now());

    final DateTime jour;
    final texte = params['date'];
    if (texte == null) {
      jour = aujourdhui;
    } else {
      final lu = _lireDate(texte);
      if (lu == null) {
        return _erreur(400, 'date incorrecte : $texte (format AAAA-MM-JJ)');
      }
      jour = lu;
    }
    final dernier = aujourdhui.add(const Duration(days: joursDeProgramme - 1));
    if (jour.isBefore(aujourdhui) || jour.isAfter(dernier)) {
      return _erreur(
        400,
        'date hors du programme : du ${_iso(aujourdhui)} au ${_iso(dernier)}',
      );
    }

    var seances = programme.jour(jour);
    final film = params['film'];
    if (film != null) {
      final n = int.tryParse(film);
      if (n == null) {
        return _erreur(400, 'identifiant de film incorrect : $film');
      }
      seances = seances
          .where((s) => s.film.id == n || s.premierePartie?.id == n)
          .toList();
    }
    return _json({'date': _iso(jour), 'results': seances});
  }

  Response _seance(Request request, String id) {
    final seance = programme.parId(id);
    if (seance == null) return _erreur(404, 'aucune séance d\'identifiant $id');
    return _json(seance);
  }

  Response _accueil(Request request) => _json({
    'nom': 'API du ciné-club « Les Toiles du Panier »',
    'routes': [
      'GET /api/v1/films?q=&genre=&page=&limite=',
      'GET /api/v1/films/{id}',
      'GET /api/v1/genres',
      'GET /api/v1/salles',
      'GET /api/v1/seances?date=AAAA-MM-JJ&film=',
      'GET /api/v1/seances/{id}',
      'GET /api/v1/tarifs',
    ],
    'pannes':
        '?panne=lent, ?panne=500 ou ?panne=json sur n\'importe quelle route',
  });

  Response _inconnue(Request request) =>
      _erreur(404, 'adresse inconnue : /${request.url.path}');

  // --- les middlewares --------------------------------------------------

  /// Autorise les applications web d'autres origines (Flutter dans Chrome)
  /// à lire les réponses. Sans cet en-tête, le navigateur les bloque.
  static Middleware get _cors => (Handler inner) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response(204, headers: _enTetesCors);
      }
      final response = await inner(request);
      return response.change(headers: _enTetesCors);
    };
  };

  static const _enTetesCors = {
    'access-control-allow-origin': '*',
    'access-control-allow-methods': 'GET, OPTIONS',
    'access-control-allow-headers': 'content-type',
  };

  /// L'API est en lecture seule.
  static Middleware get _getSeulement => (Handler inner) {
    return (Request request) {
      if (request.method != 'GET' && request.method != 'HEAD') {
        return _erreur(405, 'méthode ${request.method} non autorisée');
      }
      return inner(request);
    };
  };

  /// `?panne=lent|500|json` : pour tester la gestion des erreurs d'une
  /// application sur le vrai serveur.
  Middleware get _pannes => (Handler inner) {
    return (Request request) async {
      switch (request.url.queryParameters['panne']) {
        case 'lent':
          await Future<void>.delayed(delaiPanne);
        case '500':
          return _erreur(500, 'panne simulée du serveur');
        case 'json':
          return Response.ok('{"results": [', headers: _enTeteJson);
      }
      return inner(request);
    };
  };

  // --- outils -----------------------------------------------------------

  static const _enTeteJson = {
    'content-type': 'application/json; charset=utf-8',
  };

  static Response _json(Object? data) =>
      Response.ok(jsonEncode(data), headers: _enTeteJson);

  static Response _erreur(int status, String message) => Response(
    status,
    body: jsonEncode({'status': status, 'message': message}),
    headers: _enTeteJson,
  );

  static DateTime _jour(DateTime d) => DateTime(d.year, d.month, d.day);

  static String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

  /// `2026-10-05` donne le 5 octobre ; `2026-02-30` donne `null` (et non
  /// le 2 mars, comme le ferait `DateTime.parse`).
  static DateTime? _lireDate(String texte) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(texte);
    if (m == null) return null;
    final (a, mo, j) = (
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
    final d = DateTime(a, mo, j);
    if (d.year != a || d.month != mo || d.day != j) return null;
    return d;
  }
}
