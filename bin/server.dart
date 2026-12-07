// Serveur de l'API du ciné-club.
//
// Lancement : dart run bin/server.dart      (port 8080, ou variable PORT)
// Puis :      http://localhost:8080/api/v1/seances
//
// Les horaires sont ceux de l'horloge de la machine : lancer le serveur à
// l'heure de Paris (TZ=Europe/Paris sur un serveur Linux).
import 'dart:io';

import 'package:cineclub_api/cineclub_api.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

Future<void> main() async {
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final films = Platform.script.resolve('../data/films.json').toFilePath();
  final api = CineClubApi(Catalogue.depuisFichier(films), now: DateTime.now);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(api.handler);
  final server = await io.serve(handler, InternetAddress.anyIPv4, port);
  print('API du ciné-club : http://localhost:${server.port}/api/v1/seances');
}
