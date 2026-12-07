import 'dart:convert';

import 'package:cineclub_api/cineclub_api.dart';
import 'package:shelf/shelf.dart';

/// Le vrai catalogue du ciné-club.
final catalogue = Catalogue.depuisFichier('data/films.json');

/// Lundi 5 octobre 2026, 10 h : l'heure qu'il est pour tous les tests.
final maintenant = DateTime(2026, 10, 5, 10);

/// L'API, avec une horloge arrêtée et une panne lente très courte.
final api = CineClubApi(
  catalogue,
  now: () => maintenant,
  delaiPanne: const Duration(milliseconds: 50),
);

/// Envoie une requête à l'API **sans réseau** : un handler n'est qu'une
/// fonction qui reçoit une Request et renvoie une Response.
Future<Response> envoyer(String chemin, {String methode = 'GET'}) async =>
    api.handler(Request(methode, Uri.parse('http://localhost$chemin')));

/// Le corps JSON d'une réponse.
Future<dynamic> corps(Response response) async =>
    jsonDecode(await response.readAsString());
