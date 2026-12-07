# API du ciné-club « Les Toiles du Panier »

API en lecture seule du projet Flutter de BTS SIO (application de
ciné-club). Elle est en ligne à l'adresse <https://cine.aleph1.fr> : ce
dépôt sert à la **lancer sur son poste** quand le réseau manque, et à lire
comment elle est faite. C'est aussi le corrigé du TP12 (bonus).

```bash
dart pub get
dart test                        # 36 tests, un seul passe par le réseau
dart run bin/server.dart         # port 8080, ou variable PORT
```

Le serveur répond alors sur <http://localhost:8080> : dans votre
application, il suffit de changer l'adresse de base de l'API, qui n'est
écrite qu'à un seul endroit.

## Routes

| Requête | Résultat |
|---|---|
| `GET /api/v1/films?q=&genre=&page=&limite=` | `{total, page, limite, results}` ; `q` cherche dans le titre et la réalisation, sans accents |
| `GET /api/v1/films/{id}` | un film complet, avec son affiche (URL, licence, crédit) |
| `GET /api/v1/genres` | les genres, triés |
| `GET /api/v1/salles` | les deux salles et leur nombre de places |
| `GET /api/v1/seances?date=AAAA-MM-JJ&film=` | `{date, results}` : les 6 séances du jour (aujourd'hui par défaut, 14 jours de programme) |
| `GET /api/v1/seances/{id}` | une séance (`20261005-1-2030`) |
| `GET /api/v1/tarifs` | les tarifs, prix en centimes |

- Erreurs : vrai code HTTP (400, 404, 405, 500) et corps
  `{"status": ..., "message": ...}`.
- `?panne=lent|500|json` sur n'importe quelle route, pour tester la gestion
  des erreurs d'une application sur le vrai serveur.
- En-tête `Access-Control-Allow-Origin: *` : utilisable depuis Flutter web.
- `debut` d'une séance : heure de Paris **sans fuseau**
  (`2026-10-05T20:30`), lisible par `DateTime.parse`.

## Le programme

Il n'est stocké nulle part : `Programme.jour(date)` le tire au hasard avec
une graine qui dépend de la date. Le même jour donne toujours le même
programme, sur tous les serveurs. Une séance = un long métrage + un court
en première partie s'il tient avant la séance suivante.

## Héberger

`TZ=Europe/Paris` est indispensable : les séances sont calculées à
l'heure locale de la machine. Le serveur ne dépend que de Dart. Sur un
serveur Linux :

```bash
dart compile exe bin/server.dart -o bin/server   # binaire autonome
TZ=Europe/Paris PORT=8080 bin/server
```

Le binaire se compile **sur la machine qui l'exécute** : un binaire
compilé sous macOS ne démarre pas sous Linux. Les élèves peuvent aussi
lancer le serveur sur leur poste (`dart run bin/server.dart`) si le
réseau tombe.

## Les données

`data/films.json` : 27 films (7 longs, 20 courts), produits par
`outils/construire_films.py` à partir de `outils/wikidata-brut.json`
(requêtes du 5 octobre 2026 à fr.wikipedia.org, Wikidata et Wikimedia
Commons) :

- année, durée, réalisation : **Wikidata** (CC0) ;
- affiches : miniatures **Wikimedia Commons**, toutes dans le domaine
  public, avec leur crédit et leur page source ; *Taris, roi de l'eau*
  n'en a pas (cas utile pour tester une affiche absente) ;
- titres, résumés, genres : rédigés pour le cours.

Ne sont gardés que les films dont **tous** les auteurs connus de Wikidata
(réalisation, scénario, musique) sont morts avant 1956 : domaine public en
France en 2026 (70 ans après la mort du dernier auteur). Wikidata peut
être incomplet : la vérification est à refaire avant toute projection
publique. L'API, elle, ne diffuse que des faits et des images du domaine
public. Ont été écartés pour cette raison, entre autres : *Le Cabinet du
docteur Caligari*, *Faust*, *Nanouk l'Esquimau*, *Intolérance*, les films
de Chaplin, de Keaton, et *Metropolis*.
