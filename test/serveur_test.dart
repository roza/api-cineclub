import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shelf/shelf_io.dart' as io;
import 'package:test/test.dart';

import 'helpers.dart';

/// Un seul test passe par le réseau : il vérifie que le serveur démarre et
/// que les accents arrivent intacts chez un vrai client HTTP.
void main() {
  late HttpServer serveur;

  setUp(() async {
    // port 0 : le système choisit un port libre
    serveur = await io.serve(api.handler, InternetAddress.loopbackIPv4, 0);
  });

  tearDown(() => serveur.close(force: true));

  test('un vrai client HTTP lit la réponse', () async {
    final r = await http.get(
      Uri.http('localhost:${serveur.port}', '/api/v1/films', {'q': 'fièvre'}),
    );
    expect(r.statusCode, equals(200));
    final data = jsonDecode(utf8.decode(r.bodyBytes));
    expect(data['results'].single['titre'], equals('Fièvre'));
  });
}
