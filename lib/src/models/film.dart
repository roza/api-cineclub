/// L'affiche d'un film : une image de Wikimedia Commons, avec sa licence.
class Affiche {
  final String url;
  final String licence;
  final String credit;

  /// La page Commons de l'image, où l'on trouve tous les détails.
  final String source;

  const Affiche({
    required this.url,
    required this.licence,
    required this.credit,
    required this.source,
  });

  factory Affiche.fromJson(Map<String, dynamic> json) => Affiche(
    url: json['url'] as String,
    licence: json['licence'] as String,
    credit: json['credit'] as String,
    source: json['source'] as String,
  );

  Map<String, dynamic> toJson() => {
    'url': url,
    'licence': licence,
    'credit': credit,
    'source': source,
  };
}

/// Un film du catalogue du ciné-club.
class Film {
  /// En dessous de cette durée, un film est un court métrage : il passe en
  /// première partie d'un long.
  static const dureeCourtMetrage = 40;

  final int id;
  final String titre;
  final int annee;
  final List<String> realisation;

  /// Durée en minutes.
  final int duree;
  final List<String> genres;
  final String resume;
  final Affiche? affiche;

  /// Identifiant Wikidata, d'où viennent l'année, la durée et la réalisation.
  final String wikidata;

  const Film({
    required this.id,
    required this.titre,
    required this.annee,
    required this.realisation,
    required this.duree,
    required this.genres,
    required this.resume,
    required this.wikidata,
    this.affiche,
  });

  bool get estCourt => duree < dureeCourtMetrage;

  factory Film.fromJson(Map<String, dynamic> json) {
    if (json case {
      'id': int id,
      'titre': String titre,
      'annee': int annee,
      'realisation': List realisation,
      'duree': int duree,
      'genres': List genres,
      'resume': String resume,
      'wikidata': String wikidata,
    }) {
      final affiche = json['affiche'];
      return Film(
        id: id,
        titre: titre,
        annee: annee,
        realisation: realisation.cast<String>(),
        duree: duree,
        genres: genres.cast<String>(),
        resume: resume,
        wikidata: wikidata,
        affiche: affiche == null
            ? null
            : Affiche.fromJson(affiche as Map<String, dynamic>),
      );
    }
    throw FormatException('film incorrect : $json');
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'titre': titre,
    'annee': annee,
    'realisation': realisation,
    'duree': duree,
    'genres': genres,
    'resume': resume,
    'affiche': affiche?.toJson(),
    'wikidata': wikidata,
  };

  /// La version courte, utilisée dans les séances.
  Map<String, dynamic> toResumeJson() => {
    'id': id,
    'titre': titre,
    'annee': annee,
    'duree': duree,
    'affiche': affiche?.url,
  };
}
