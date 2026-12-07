/// Les tarifs du ciné-club. Les prix sont en centimes : pas de `double`
/// pour de l'argent (0.1 + 0.2 ne vaut pas exactement 0.3).
enum Tarif {
  plein('plein', 'Plein tarif', 800),
  reduit('reduit', 'Tarif réduit (étudiants, demandeurs d\'emploi)', 600),
  moinsDe14('moins_de_14', 'Moins de 14 ans', 400),
  adherent('adherent', 'Adhérent du ciné-club', 500);

  final String code;
  final String libelle;
  final int prixCentimes;

  const Tarif(this.code, this.libelle, this.prixCentimes);

  Map<String, dynamic> toJson() => {
    'code': code,
    'libelle': libelle,
    'prix_centimes': prixCentimes,
  };
}
